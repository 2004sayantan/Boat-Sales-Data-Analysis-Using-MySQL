-- ============================================================
-- 06. GROUP BY & HAVING — SOLUTIONS
-- Dataset : boat_sales
-- Notes   : signup_date is VARCHAR -> CAST to DATE.
--           returns.order_detail_id is INT while
--           order_details.order_detail_id is DECIMAL(18,2)
--           -> CAST when joining the two tables.
--           total_price is already net of discount, so the
--           discount amount = quantity * unit_price * discount_percent/100.
-- ============================================================

-- Q1. Count customers in each city.
SELECT city, COUNT(*) AS customer_count
FROM customers
GROUP BY city
ORDER BY customer_count DESC;

-- Q2. Show the total number of orders by order status for the year 2025.
SELECT order_status, COUNT(*) AS total_orders
FROM orders
WHERE YEAR(order_date) = 2025
GROUP BY order_status;

-- Q3. List product categories where the average product price is greater than 40,000.
SELECT category, ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY category
HAVING AVG(price) > 40000;

-- Q4. Show cities in Maharashtra that have more than 30 customers.
SELECT city, COUNT(*) AS customer_count
FROM customers
WHERE state = 'Maharashtra'
GROUP BY city
HAVING COUNT(*) > 30;

-- Q5. For the year 2024, list months with at least 100 orders.
SELECT MONTH(order_date)     AS order_month,
       MONTHNAME(order_date) AS month_name,
       COUNT(*)              AS total_orders
FROM orders
WHERE YEAR(order_date) = 2024
GROUP BY MONTH(order_date), MONTHNAME(order_date)
HAVING COUNT(*) >= 100
ORDER BY order_month;

-- Q6. For each product category, count products priced above 50,000
--     and return only those categories with at least 5 such products.
SELECT category, COUNT(*) AS premium_product_count
FROM products
WHERE price > 50000
GROUP BY category
HAVING COUNT(*) >= 5;

-- Q7. List customers who placed more than 3 orders during 2025.
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       COUNT(o.order_id) AS orders_2025
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE YEAR(o.order_date) = 2025
GROUP BY c.customer_id, customer_name
HAVING COUNT(o.order_id) > 3
ORDER BY orders_2025 DESC;

-- Q8. Show brands whose total units sold during 2025 exceed 1,000.
SELECT p.brand, SUM(od.quantity) AS total_units_sold
FROM order_details od
JOIN orders  o ON o.order_id  = od.order_id
JOIN products p ON p.product_id = od.product_id
WHERE YEAR(o.order_date) = 2025
GROUP BY p.brand
HAVING SUM(od.quantity) > 1000
ORDER BY total_units_sold DESC;

-- Q9. Considering only customers who signed up in 2024, list states where
--     the average customer age is above 30 and there are at least 10 customers.
SELECT state,
       ROUND(AVG(age), 1) AS avg_age,
       COUNT(*)           AS customer_count
FROM customers
WHERE YEAR(CAST(signup_date AS DATE)) = 2024
GROUP BY state
HAVING AVG(age) > 30
   AND COUNT(*) >= 10
ORDER BY avg_age DESC;

-- Q10. For shipped orders only, list months where the total discount
--      across all order lines exceeded 5,000.
-- Discount amount per line = quantity * unit_price * discount_percent / 100
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
       ROUND(SUM(od.quantity * od.unit_price * od.discount_percent / 100), 2) AS total_discount
FROM orders o
JOIN order_details od ON od.order_id = o.order_id
WHERE o.order_status = 'Shipped'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
HAVING SUM(od.quantity * od.unit_price * od.discount_percent / 100) > 5000
ORDER BY order_month;

-- Q11. For returns in 2025, list cities with at least 5 returned line items.
-- returns.order_detail_id (INT) vs order_details.order_detail_id (DECIMAL) -> CAST
SELECT c.city, COUNT(*) AS returned_items
FROM returns r
JOIN order_details od ON CAST(od.order_detail_id AS SIGNED) = r.order_detail_id
JOIN orders  o ON o.order_id     = od.order_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE YEAR(r.return_date) = 2025
GROUP BY c.city
HAVING COUNT(*) >= 5
ORDER BY returned_items DESC;

-- Q12. For 2024, list product sub-categories that sold at least 200 total
--      units and appeared in at least 20 distinct orders.
SELECT p.sub_category,
       SUM(od.quantity)             AS total_units,
       COUNT(DISTINCT od.order_id)  AS distinct_orders
FROM order_details od
JOIN orders  o ON o.order_id  = od.order_id
JOIN products p ON p.product_id = od.product_id
WHERE YEAR(o.order_date) = 2024
GROUP BY p.sub_category
HAVING SUM(od.quantity) >= 200
   AND COUNT(DISTINCT od.order_id) >= 20
ORDER BY total_units DESC;
