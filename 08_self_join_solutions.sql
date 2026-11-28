-- ============================================================
-- 08. SELF JOIN — SOLUTIONS
-- Dataset : boat_sales
-- ============================================================

-- Q1. Find pairs of customers who live in the same city but have
--     different last names.
-- c1.customer_id < c2.customer_id avoids duplicate/mirror pairs.
SELECT c1.city,
       CONCAT(c1.first_name, ' ', c1.last_name) AS customer_1,
       CONCAT(c2.first_name, ' ', c2.last_name) AS customer_2
FROM customers c1
JOIN customers c2
  ON c1.city = c2.city
 AND c1.customer_id < c2.customer_id
 AND c1.last_name <> c2.last_name
LIMIT 100;   -- large output; remove LIMIT to see all pairs

-- Q2. List pairs of customers with the same last name, then group them by
--     last name and return only those last names shared by more than 3 customers.
SELECT c1.last_name,
       COUNT(DISTINCT c1.customer_id) AS customers_with_this_last_name
FROM customers c1
JOIN customers c2
  ON c1.last_name = c2.last_name
 AND c1.customer_id <> c2.customer_id
GROUP BY c1.last_name
HAVING COUNT(DISTINCT c1.customer_id) > 3
ORDER BY customers_with_this_last_name DESC;

-- Q3. For the year 2025, identify customers who placed more than one order
--     on the same date; show each customer with the specific dates involved.
SELECT DISTINCT o1.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       o1.order_date
FROM orders o1
JOIN orders o2
  ON o1.customer_id = o2.customer_id
 AND o1.order_date  = o2.order_date
 AND o1.order_id    < o2.order_id
JOIN customers c ON c.customer_id = o1.customer_id
WHERE YEAR(o1.order_date) = 2025
ORDER BY o1.order_date;

-- Q4. Within each brand, find pairs of products where one item's price is
--     at least 50% higher than the other; return only such pairs.
SELECT p1.brand,
       p1.product_name AS cheaper_product,  p1.price AS cheaper_price,
       p2.product_name AS pricier_product,  p2.price AS pricier_price,
       ROUND((p2.price / p1.price - 1) * 100, 1) AS pct_higher
FROM products p1
JOIN products p2
  ON p1.brand = p2.brand
 AND p1.product_id <> p2.product_id
 AND p2.price >= p1.price * 1.5
ORDER BY p1.brand, pct_higher DESC;

-- Q5. For returns within the same month, find reasons that occurred on 3 or
--     more different days of that month; list reason–month combinations.
-- Triple self-join: r1, r2, r3 = three returns with the same reason in the
-- same month but on three different days.
SELECT DISTINCT r1.reason,
       DATE_FORMAT(r1.return_date, '%Y-%m') AS return_month
FROM returns r1
JOIN returns r2
  ON r1.reason = r2.reason
 AND DATE_FORMAT(r1.return_date, '%Y-%m') = DATE_FORMAT(r2.return_date, '%Y-%m')
 AND DAY(r1.return_date) < DAY(r2.return_date)
JOIN returns r3
  ON r2.reason = r3.reason
 AND DATE_FORMAT(r2.return_date, '%Y-%m') = DATE_FORMAT(r3.return_date, '%Y-%m')
 AND DAY(r2.return_date) < DAY(r3.return_date)
ORDER BY return_month, r1.reason;

-- Q6. Identify dates on which multiple customers placed their FIRST-ever
--     order; show the date and count, keeping only dates with >= 5 first-orders.
-- Self anti-join: an order is a customer's first order when no earlier
-- order (o2) exists for that same customer.
SELECT o1.order_date,
       COUNT(DISTINCT o1.customer_id) AS first_order_customers
FROM orders o1
LEFT JOIN orders o2
  ON o2.customer_id = o1.customer_id
 AND o2.order_date  < o1.order_date
WHERE o2.order_id IS NULL
GROUP BY o1.order_date
HAVING COUNT(DISTINCT o1.customer_id) >= 5
ORDER BY first_order_customers DESC, o1.order_date;
