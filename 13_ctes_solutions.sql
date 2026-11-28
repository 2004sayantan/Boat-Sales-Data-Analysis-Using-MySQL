-- ============================================================
-- 13. CTEs (COMMON TABLE EXPRESSIONS) — SOLUTIONS
-- Dataset : boat_sales
-- Notes   : Requires MySQL 8.0+ (or MariaDB 10.2+).
--           signup_date is VARCHAR -> CAST to DATE.
--           returns.order_detail_id INT vs
--           order_details.order_detail_id DECIMAL -> CAST in joins.
-- ============================================================
-- Performance tip: returns.order_detail_id has no index by default.
-- For faster joins on larger data, run once:
--   CREATE INDEX ix_returns_od ON returns(order_detail_id);

-- Q1. Build a CTE that calculates the total amount per order, then use it
--     to list the top orders for each state in a selected year.
SET @yr := 2025;

WITH order_totals AS (
    SELECT o.order_id, o.customer_id, o.order_date,
           SUM(od.total_price) AS order_amount
    FROM orders o
    JOIN order_details od ON od.order_id = o.order_id
    WHERE YEAR(o.order_date) = @yr
    GROUP BY o.order_id, o.customer_id, o.order_date
)
SELECT state, order_id, order_date,
       ROUND(order_amount, 2) AS order_amount,
       rank_in_state
FROM ( SELECT c.state, ot.order_id, ot.order_date, ot.order_amount,
              RANK() OVER (PARTITION BY c.state
                           ORDER BY ot.order_amount DESC) AS rank_in_state
       FROM order_totals ot
       JOIN customers c ON c.customer_id = ot.customer_id ) ranked
WHERE rank_in_state <= 3          -- top 3 orders per state
ORDER BY state, rank_in_state;

-- Q2. Using a CTE that identifies the first order date per customer, return
--     customers whose first order occurred within 30 days of signup.
WITH first_orders AS (
    SELECT customer_id, MIN(order_date) AS first_order_date
    FROM orders
    GROUP BY customer_id
)
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       CAST(c.signup_date AS DATE)            AS signup_date,
       fo.first_order_date,
       DATEDIFF(fo.first_order_date, CAST(c.signup_date AS DATE)) AS days_after_signup
FROM customers c
JOIN first_orders fo ON fo.customer_id = c.customer_id
WHERE DATEDIFF(fo.first_order_date, CAST(c.signup_date AS DATE)) BETWEEN 0 AND 30
ORDER BY days_after_signup;

-- Q3. CTE with monthly revenue per category; list categories whose
--     month-over-month revenue grew for at least three consecutive months.
-- Three consecutive growth months = current > previous, previous > one
-- before it, and that one > the month before it (checked with LAG chains).
WITH monthly_rev AS (
    SELECT p.category,
           DATE_FORMAT(o.order_date, '%Y-%m') AS rev_month,
           SUM(od.total_price) AS revenue
    FROM order_details od
    JOIN orders  o ON o.order_id  = od.order_id
    JOIN products p ON p.product_id = od.product_id
    GROUP BY p.category, rev_month
),
with_lags AS (
    SELECT category, rev_month, revenue,
           LAG(revenue, 1) OVER (PARTITION BY category ORDER BY rev_month) AS prev1,
           LAG(revenue, 2) OVER (PARTITION BY category ORDER BY rev_month) AS prev2,
           LAG(revenue, 3) OVER (PARTITION BY category ORDER BY rev_month) AS prev3
    FROM monthly_rev
)
SELECT DISTINCT category
FROM with_lags
WHERE revenue > prev1
  AND prev1   > prev2
  AND prev2   > prev3;

-- Q4. CTE computing return rate per brand for a selected year; list brands
--     whose return rate is above the overall average brand return rate.
SET @yr := 2025;

WITH brand_rates AS (
    SELECT p.brand,
           SUM(od.quantity) AS units_sold,
           COALESCE(SUM(ret.units_returned), 0) AS units_returned,
           COALESCE(SUM(ret.units_returned), 0) * 100.0
               / SUM(od.quantity) AS return_rate_pct
    FROM order_details od
    JOIN orders  o ON o.order_id  = od.order_id
    JOIN products p ON p.product_id = od.product_id
    LEFT JOIN ( SELECT CAST(od2.order_detail_id AS SIGNED) AS odid,
                       SUM(od2.quantity) AS units_returned
                FROM returns r
                JOIN order_details od2
                     ON CAST(od2.order_detail_id AS SIGNED) = r.order_detail_id
                WHERE YEAR(r.return_date) = @yr
                GROUP BY odid ) ret
           ON ret.odid = CAST(od.order_detail_id AS SIGNED)
    WHERE YEAR(o.order_date) = @yr
    GROUP BY p.brand
)
SELECT brand, units_sold, units_returned,
       ROUND(return_rate_pct, 2) AS return_rate_pct,
       ( SELECT ROUND(AVG(return_rate_pct), 2) FROM brand_rates ) AS overall_avg_rate
FROM brand_rates
WHERE return_rate_pct > ( SELECT AVG(return_rate_pct) FROM brand_rates )
ORDER BY return_rate_pct DESC;

-- Q5. CTE tagging each order line into discount buckets + an order-level
--     summary; return orders where high-discount lines contribute more
--     than half of the order's revenue.
WITH tagged_lines AS (
    SELECT od.order_id, od.total_price,
           CASE WHEN od.discount_percent >= 20 THEN 'High' ELSE 'Regular' END AS bucket
    FROM order_details od
),
order_summary AS (
    SELECT order_id,
           SUM(total_price) AS order_revenue,
           SUM(CASE WHEN bucket = 'High' THEN total_price ELSE 0 END) AS high_disc_revenue
    FROM tagged_lines
    GROUP BY order_id
)
SELECT order_id,
       ROUND(order_revenue, 2)     AS order_revenue,
       ROUND(high_disc_revenue, 2) AS high_discount_revenue,
       ROUND(high_disc_revenue * 100.0 / order_revenue, 1) AS high_disc_share_pct
FROM order_summary
WHERE high_disc_revenue > order_revenue / 2
ORDER BY high_disc_share_pct DESC;

-- Q6. RECURSIVE CTE: generate a continuous day series for a selected year,
--     compare with order activity; list zero-order dates and the longest
--     streak of consecutive zero-order days.
SET @yr := 2024;

-- (a) all zero-order dates
WITH RECURSIVE day_series AS (
    SELECT MAKEDATE(@yr, 1) AS d
    UNION ALL
    SELECT d + INTERVAL 1 DAY
    FROM day_series
    WHERE d < MAKEDATE(@yr, 1) + INTERVAL 1 YEAR - INTERVAL 1 DAY
)
SELECT ds.d AS zero_order_date
FROM day_series ds
LEFT JOIN orders o ON o.order_date = ds.d
WHERE o.order_id IS NULL
ORDER BY ds.d;

-- (b) longest streak of consecutive zero-order days
--     (gaps & islands: date minus its row number is constant per streak)
WITH RECURSIVE day_series AS (
    SELECT MAKEDATE(@yr, 1) AS d
    UNION ALL
    SELECT d + INTERVAL 1 DAY
    FROM day_series
    WHERE d < MAKEDATE(@yr, 1) + INTERVAL 1 YEAR - INTERVAL 1 DAY
),
zero_days AS (
    SELECT ds.d
    FROM day_series ds
    LEFT JOIN orders o ON o.order_date = ds.d
    WHERE o.order_id IS NULL
),
islands AS (
    SELECT d,
           DATE_SUB(d, INTERVAL ROW_NUMBER() OVER (ORDER BY d) DAY) AS grp
    FROM zero_days
)
SELECT MIN(d) AS streak_start,
       MAX(d) AS streak_end,
       COUNT(*) AS streak_length_days
FROM islands
GROUP BY grp
ORDER BY streak_length_days DESC
LIMIT 1;

-- Q7. RECURSIVE CTE: month series for a selected year per product category,
--     LEFT JOIN monthly sales; return categories with at least two
--     NON-ADJACENT months below a chosen sales threshold.
SET @yr        := 2024;
SET @threshold := 50000;

WITH RECURSIVE month_series AS (
    SELECT 1 AS m
    UNION ALL
    SELECT m + 1 FROM month_series WHERE m < 12
),
cat_months AS (                       -- every category x every month
    SELECT p.category, ms.m
    FROM ( SELECT DISTINCT category FROM products ) p
    CROSS JOIN month_series ms
),
monthly_sales AS (
    SELECT p.category, MONTH(o.order_date) AS m,
           SUM(od.total_price) AS revenue
    FROM order_details od
    JOIN orders  o ON o.order_id  = od.order_id
    JOIN products p ON p.product_id = od.product_id
    WHERE YEAR(o.order_date) = @yr
    GROUP BY p.category, m
),
flagged AS (                          -- months below the threshold
    SELECT cm.category, cm.m,
           COALESCE(s.revenue, 0) AS revenue
    FROM cat_months cm
    LEFT JOIN monthly_sales s
           ON s.category = cm.category AND s.m = cm.m
    WHERE COALESCE(s.revenue, 0) < @threshold
)
SELECT DISTINCT f1.category
FROM flagged f1
JOIN flagged f2
  ON f1.category = f2.category
 AND f2.m - f1.m > 1                  -- non-adjacent = gap of 2+ months
ORDER BY f1.category;
