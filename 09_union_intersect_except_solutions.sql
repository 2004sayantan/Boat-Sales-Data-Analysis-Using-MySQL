-- ============================================================
-- 09. UNION, INTERSECT & EXCEPT — SOLUTIONS
-- Dataset : boat_sales
-- Notes   : shipping_address format is
--           'house_no, City, State - PIN'
--           -> city  = 2nd comma-separated part
--           -> state = part between the 2nd comma and ' - '
--           INTERSECT / EXCEPT need MySQL 8.0.31+ (or MariaDB 10.3+).
--           IN / NOT IN alternatives are shown where useful.
-- ============================================================
-- Performance tip: returns.order_detail_id has no index by default.
-- For faster joins on larger data, run once:
--   CREATE INDEX ix_returns_od ON returns(order_detail_id);

-- Q1. List all distinct cities from the customers table combined with all
--     distinct shipping cities from orders. (UNION removes duplicates)
SELECT DISTINCT city AS city_name
FROM customers
UNION
SELECT DISTINCT TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(shipping_address, ',', 2), ',', -1))
FROM orders
ORDER BY city_name;

-- Q2. Show all products that have been ordered and also exist in the
--     products catalog. (INTERSECT)
SELECT product_id FROM order_details
INTERSECT
SELECT product_id FROM products;

-- Q3. Find customers who have placed orders but are not listed in the
--     returns table. (EXCEPT)
SELECT o.customer_id
FROM orders o
EXCEPT
SELECT o2.customer_id
FROM returns r
JOIN order_details od ON CAST(od.order_detail_id AS SIGNED) = r.order_detail_id
JOIN orders o2        ON o2.order_id = od.order_id;

-- Q4. Return email addresses that appear both in the customers table and in
--     the list of contacts who registered in 2025. (INTERSECT)
-- signup_date is VARCHAR -> CAST to DATE.
SELECT email FROM customers
INTERSECT
SELECT email
FROM customers
WHERE YEAR(CAST(signup_date AS DATE)) = 2025;

-- Q5. Display the list of product categories that were sold in 2024 and
--     also in 2025. (INTERSECT)
SELECT p.category
FROM order_details od
JOIN orders  o ON o.order_id  = od.order_id
JOIN products p ON p.product_id = od.product_id
WHERE YEAR(o.order_date) = 2024
INTERSECT
SELECT p.category
FROM order_details od
JOIN orders  o ON o.order_id  = od.order_id
JOIN products p ON p.product_id = od.product_id
WHERE YEAR(o.order_date) = 2025;

-- Q6. Find customers who placed orders in January 2025 but not in
--     February 2025. (EXCEPT)
SELECT customer_id
FROM orders
WHERE order_date >= '2025-01-01' AND order_date < '2025-02-01'
EXCEPT
SELECT customer_id
FROM orders
WHERE order_date >= '2025-02-01' AND order_date < '2025-03-01';

-- Q7. Return brands that appear in the products table and also in orders
--     where the average discount > 10%. (INTERSECT)
SELECT brand FROM products
INTERSECT
SELECT p.brand
FROM order_details od
JOIN products p ON p.product_id = od.product_id
GROUP BY p.brand
HAVING AVG(od.discount_percent) > 10;

-- Q8. List customer IDs who have made payments using Credit Card
--     and also UPI. (INTERSECT)
SELECT customer_id FROM orders WHERE payment_method = 'Credit Card'
INTERSECT
SELECT customer_id FROM orders WHERE payment_method = 'UPI';

-- Q9. Show product IDs that were returned in 2024 but not in 2025. (EXCEPT)
SELECT od.product_id
FROM returns r
JOIN order_details od ON CAST(od.order_detail_id AS SIGNED) = r.order_detail_id
WHERE YEAR(r.return_date) = 2024
EXCEPT
SELECT od.product_id
FROM returns r
JOIN order_details od ON CAST(od.order_detail_id AS SIGNED) = r.order_detail_id
WHERE YEAR(r.return_date) = 2025;

-- Q10. Find states that have customers but no orders shipped to them yet. (EXCEPT)
SELECT DISTINCT state
FROM customers
EXCEPT
SELECT DISTINCT TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(shipping_address, ' - ', 1), ',', -1))
FROM orders;
