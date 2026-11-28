-- ============================================================
-- 10. CASE OPERATOR — SOLUTIONS
-- Dataset : boat_sales
-- ============================================================

-- Q1. Classify orders by delivery speed: within 3 days of order date = Fast,
--     within 7 days = Normal, else Delayed.
SELECT order_id, order_date, delivery_date,
       DATEDIFF(delivery_date, order_date) AS days_to_deliver,
       CASE
           WHEN delivery_date IS NULL                        THEN 'Not Delivered'
           WHEN DATEDIFF(delivery_date, order_date) <= 3     THEN 'Fast'
           WHEN DATEDIFF(delivery_date, order_date) <= 7     THEN 'Normal'
           ELSE 'Delayed'
       END AS delivery_speed
FROM orders;

-- Q2. Report of customers by age group: Youth (under 25), Adult (25–40),
--     Senior (above 40) — counted in transpose style (one row, 3 columns).
SELECT SUM(CASE WHEN age < 25                   THEN 1 ELSE 0 END) AS youth,
       SUM(CASE WHEN age BETWEEN 25 AND 40      THEN 1 ELSE 0 END) AS adult,
       SUM(CASE WHEN age > 40                   THEN 1 ELSE 0 END) AS senior
FROM customers;

-- Q3. For each product category, show total revenue and classify performance:
--     High Revenue (> 1,00,000), Medium (50,000–1,00,000), Low (< 50,000).
SELECT p.category,
       ROUND(SUM(od.total_price), 2) AS total_revenue,
       CASE
           WHEN SUM(od.total_price) > 100000                     THEN 'High Revenue'
           WHEN SUM(od.total_price) BETWEEN 50000 AND 100000     THEN 'Medium Revenue'
           ELSE 'Low Revenue'
       END AS performance
FROM products p
JOIN order_details od ON od.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

-- Q4. Pivot the returns table: count how many returns are in each refund
--     status (Approved, Pending, Processed) — transposed columns via CASE.
SELECT SUM(CASE WHEN refund_status = 'Approved'  THEN 1 ELSE 0 END) AS approved,
       SUM(CASE WHEN refund_status = 'Pending'   THEN 1 ELSE 0 END) AS pending,
       SUM(CASE WHEN refund_status = 'Processed' THEN 1 ELSE 0 END) AS processed
FROM returns;

-- Q5. For each state, count orders by payment method (Credit Card, UPI, Cash)
--     using CASE; return only states where at least two of these methods
--     are used significantly (>= 50 orders each here — adjust as needed).
SET @min_orders := 50;

SELECT c.state,
       SUM(CASE WHEN o.payment_method = 'Credit Card'      THEN 1 ELSE 0 END) AS credit_card_orders,
       SUM(CASE WHEN o.payment_method = 'UPI'              THEN 1 ELSE 0 END) AS upi_orders,
       SUM(CASE WHEN o.payment_method = 'Cash on Delivery' THEN 1 ELSE 0 END) AS cash_orders
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.state
HAVING ( (credit_card_orders >= @min_orders)
       + (upi_orders         >= @min_orders)
       + (cash_orders        >= @min_orders) ) >= 2
ORDER BY c.state;
