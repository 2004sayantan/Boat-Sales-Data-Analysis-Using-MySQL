-- ============================================================
-- 12. WINDOW FUNCTIONS — SOLUTIONS
-- Dataset : boat_sales
-- Notes   : Requires MySQL 8.0+ (or MariaDB 10.2+).
--           returns.order_detail_id INT vs order_details.order_detail_id
--           DECIMAL -> CAST in joins.
-- ============================================================
-- Performance tip: returns.order_detail_id has no index by default.
-- For faster joins on larger data, run once:
--   CREATE INDEX ix_returns_od ON returns(order_detail_id);

-- Q1. For each customer, compute a running total of order amount by order
--     date, and also show the previous order's amount beside it.
WITH order_amounts AS (
    SELECT o.customer_id, o.order_id, o.order_date,
           SUM(od.total_price) AS order_amount
    FROM orders o
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY o.customer_id, o.order_id, o.order_date
)
SELECT customer_id, order_id, order_date,
       ROUND(order_amount, 2) AS order_amount,
       ROUND(SUM(order_amount) OVER (PARTITION BY customer_id
                                     ORDER BY order_date, order_id), 2) AS running_total,
       ROUND(LAG(order_amount) OVER (PARTITION BY customer_id
                                     ORDER BY order_date, order_id), 2) AS prev_order_amount
FROM order_amounts
ORDER BY customer_id, order_date, order_id;

-- Q2. For each product, calculate a 7-day moving average of units sold based
--     on order date; return only dates where the moving average increases
--     versus the prior day.
-- Daily grain per product; ROWS 6 PRECEDING = 7 most recent sale dates.
-- (On MySQL 8 you can use RANGE INTERVAL 6 DAY PRECEDING for true
--  calendar-day windows.)
WITH daily_sales AS (
    SELECT od.product_id, o.order_date,
           SUM(od.quantity) AS units_sold
    FROM order_details od
    JOIN orders o ON o.order_id = od.order_id
    GROUP BY od.product_id, o.order_date
),
mov AS (
    SELECT product_id, order_date, units_sold,
           AVG(units_sold) OVER (PARTITION BY product_id
                                 ORDER BY order_date
                                 ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS ma_7d
    FROM daily_sales
)
SELECT product_id, order_date, units_sold,
       ROUND(ma_7d, 2) AS moving_avg_7d
FROM ( SELECT m.*,
              LAG(ma_7d) OVER (PARTITION BY product_id ORDER BY order_date) AS prev_ma
       FROM mov m ) x
WHERE ma_7d > prev_ma
ORDER BY product_id, order_date;

-- Q3. Rank brands by total revenue in each calendar month and return only
--     the top 3 brands per month (ties broken with DENSE_RANK).
WITH brand_month AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
           p.brand,
           SUM(od.total_price) AS revenue
    FROM order_details od
    JOIN orders  o ON o.order_id  = od.order_id
    JOIN products p ON p.product_id = od.product_id
    GROUP BY order_month, p.brand
)
SELECT order_month, brand,
       ROUND(revenue, 2) AS revenue,
       brand_rank
FROM ( SELECT bm.*,
              DENSE_RANK() OVER (PARTITION BY order_month
                                 ORDER BY revenue DESC) AS brand_rank
       FROM brand_month bm ) ranked
WHERE brand_rank <= 3
ORDER BY order_month, brand_rank;

-- Q4. Within each state, rank customers by total quantity ordered in 2025;
--     show the top 5 per state and their share of state-level quantity.
WITH cust_qty AS (
    SELECT c.state, c.customer_id,
           CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
           SUM(od.quantity) AS total_qty
    FROM customers c
    JOIN orders  o ON o.customer_id = c.customer_id
    JOIN order_details od ON od.order_id = o.order_id
    WHERE YEAR(o.order_date) = 2025
    GROUP BY c.state, c.customer_id, customer_name
)
SELECT state, customer_id, customer_name, total_qty, state_rank,
       ROUND(total_qty * 100.0 / state_total_qty, 2) AS pct_of_state
FROM ( SELECT cq.*,
              RANK() OVER (PARTITION BY state ORDER BY total_qty DESC) AS state_rank,
              SUM(total_qty) OVER (PARTITION BY state)                 AS state_total_qty
       FROM cust_qty cq ) ranked
WHERE state_rank <= 5
ORDER BY state, state_rank;

-- Q5. For every order line, bucket the discount (Low/Medium/High) with CASE,
--     then produce a pivot-style monthly summary where each bucket is a
--     column created with windowed conditional sums.
WITH discount_lines AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
           CASE
               WHEN od.discount_percent < 10 THEN 'Low'
               WHEN od.discount_percent < 20 THEN 'Medium'
               ELSE 'High'
           END AS discount_bucket,
           od.total_price
    FROM order_details od
    JOIN orders o ON o.order_id = od.order_id
)
SELECT DISTINCT order_month,
       ROUND(SUM(CASE WHEN discount_bucket = 'Low'    THEN total_price ELSE 0 END)
             OVER (PARTITION BY order_month), 2) AS low_discount_revenue,
       ROUND(SUM(CASE WHEN discount_bucket = 'Medium' THEN total_price ELSE 0 END)
             OVER (PARTITION BY order_month), 2) AS medium_discount_revenue,
       ROUND(SUM(CASE WHEN discount_bucket = 'High'   THEN total_price ELSE 0 END)
             OVER (PARTITION BY order_month), 2) AS high_discount_revenue
FROM discount_lines
ORDER BY order_month;

-- Q6. Identify the SECOND most selling product (by total quantity) within
--     each category, using window ranking.
WITH prod_qty AS (
    SELECT p.category, p.product_id, p.product_name,
           SUM(od.quantity) AS total_qty
    FROM products p
    JOIN order_details od ON od.product_id = p.product_id
    GROUP BY p.category, p.product_id, p.product_name
)
SELECT category, product_id, product_name, total_qty, position_in_category
FROM ( SELECT pq.*,
              DENSE_RANK() OVER (PARTITION BY category
                                 ORDER BY total_qty DESC) AS position_in_category
       FROM prod_qty pq ) ranked
WHERE position_in_category = 2
ORDER BY category;

-- Q7. For each product: first order date, latest order date, and days since
--     the previous sale (LAG) for every sale event; keep gaps > 30 days.
WITH sale_events AS (
    SELECT od.product_id, o.order_date,
           SUM(od.quantity) AS units
    FROM order_details od
    JOIN orders o ON o.order_id = od.order_id
    GROUP BY od.product_id, o.order_date
)
SELECT product_id, order_date, units,
       first_sale_date, latest_sale_date,
       DATEDIFF(order_date, prev_sale_date) AS gap_days
FROM ( SELECT se.*,
              MIN(order_date) OVER (PARTITION BY product_id) AS first_sale_date,
              MAX(order_date) OVER (PARTITION BY product_id) AS latest_sale_date,
              LAG(order_date) OVER (PARTITION BY product_id
                                    ORDER BY order_date)     AS prev_sale_date
       FROM sale_events se ) x
WHERE DATEDIFF(order_date, prev_sale_date) > 30
ORDER BY product_id, order_date;

-- Q8. Return rate per brand per quarter (returned units vs sold units), then
--     list only brand-quarters where the rate is above the brand's own
--     annual average.
WITH sold AS (
    SELECT p.brand,
           YEAR(o.order_date)    AS yr,
           QUARTER(o.order_date) AS qtr,
           SUM(od.quantity)      AS units_sold
    FROM order_details od
    JOIN orders  o ON o.order_id  = od.order_id
    JOIN products p ON p.product_id = od.product_id
    GROUP BY p.brand, yr, qtr
),
returned AS (
    SELECT p.brand,
           YEAR(r.return_date)    AS yr,
           QUARTER(r.return_date) AS qtr,
           SUM(od.quantity)       AS units_returned
    FROM returns r
    JOIN order_details od ON CAST(od.order_detail_id AS SIGNED) = r.order_detail_id
    JOIN products p        ON p.product_id = od.product_id
    GROUP BY p.brand, yr, qtr
),
rates AS (
    SELECT s.brand, s.yr, s.qtr,
           s.units_sold,
           COALESCE(r.units_returned, 0) AS units_returned,
           COALESCE(r.units_returned, 0) * 100.0 / s.units_sold AS return_rate_pct
    FROM sold s
    LEFT JOIN returned r
           ON r.brand = s.brand AND r.yr = s.yr AND r.qtr = s.qtr
)
SELECT brand, yr, qtr, units_sold, units_returned,
       ROUND(return_rate_pct, 2)  AS quarterly_return_rate,
       ROUND(annual_avg_rate, 2)  AS brand_annual_avg_rate
FROM ( SELECT rt.*,
              AVG(return_rate_pct) OVER (PARTITION BY brand, yr) AS annual_avg_rate
       FROM rates rt ) x
WHERE return_rate_pct > annual_avg_rate
ORDER BY brand, yr, qtr;

-- Q9. Assign purchase-frequency segments with NTILE(4) over customers' 2024
--     order counts; return only top-quartile customers with their
--     percentile rank within their state.
WITH cust_orders AS (
    SELECT c.customer_id,
           CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
           c.state,
           COUNT(o.order_id) AS orders_2024
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE YEAR(o.order_date) = 2024
    GROUP BY c.customer_id, customer_name, c.state
),
segmented AS (
    SELECT co.*,
           NTILE(4) OVER (ORDER BY orders_2024 DESC)         AS frequency_quartile,
           PERCENT_RANK() OVER (PARTITION BY state
                                ORDER BY orders_2024)        AS pct_rank_in_state
    FROM cust_orders co
)
SELECT customer_id, customer_name, state, orders_2024,
       frequency_quartile,
       ROUND(pct_rank_in_state, 3) AS percentile_rank_in_state
FROM segmented
WHERE frequency_quartile = 1          -- 1 = highest order counts (top quartile)
ORDER BY state, orders_2024 DESC;

-- Q10. For each product: cumulative revenue along its sale timeline plus the
--      month's revenue (month-to-date at month end); return months where
--      the monthly revenue exceeds the product's 6-month moving average.
WITH monthly AS (
    SELECT od.product_id,
           DATE_FORMAT(o.order_date, '%Y-%m') AS sale_month,
           SUM(od.total_price) AS month_revenue
    FROM order_details od
    JOIN orders o ON o.order_id = od.order_id
    GROUP BY od.product_id, sale_month
),
w AS (
    SELECT m.*,
           SUM(month_revenue) OVER (PARTITION BY product_id
                                    ORDER BY sale_month)      AS cumulative_revenue,
           AVG(month_revenue) OVER (PARTITION BY product_id
                                    ORDER BY sale_month
                                    ROWS BETWEEN 5 PRECEDING
                                             AND CURRENT ROW) AS moving_avg_6m
    FROM monthly m
)
SELECT product_id, sale_month,
       ROUND(month_revenue, 2)      AS month_to_date_revenue,
       ROUND(cumulative_revenue, 2) AS cumulative_revenue,
       ROUND(moving_avg_6m, 2)      AS moving_avg_6m
FROM w
WHERE month_revenue > moving_avg_6m
ORDER BY product_id, sale_month;
