-- ============================================================
-- 11. SUBQUERIES — SOLUTIONS
-- Dataset : boat_sales
-- ============================================================

-- Q1. List all customers whose city occurs more than once in the customer list.
SELECT *
FROM customers
WHERE city IN ( SELECT city
                FROM customers
                GROUP BY city
                HAVING COUNT(*) > 1 );

-- Q2. Find the product with the second highest total sales quantity.
-- Inner query ranks products by total quantity; LIMIT 1 OFFSET 1 = 2nd place.
SELECT p.product_id, p.product_name, t.total_qty
FROM products p
JOIN ( SELECT product_id, SUM(quantity) AS total_qty
       FROM order_details
       GROUP BY product_id
       ORDER BY total_qty DESC
       LIMIT 1 OFFSET 1 ) t ON t.product_id = p.product_id;

-- Q3. Return customers who have never placed an order.
SELECT *
FROM customers c
WHERE NOT EXISTS ( SELECT 1
                   FROM orders o
                   WHERE o.customer_id = c.customer_id );

-- Q4. Identify orders where the total amount is greater than the average
--     order total across all orders.
SELECT od.order_id,
       ROUND(SUM(od.total_price), 2) AS order_total
FROM order_details od
GROUP BY od.order_id
HAVING SUM(od.total_price) >
       ( SELECT AVG(order_total)
         FROM ( SELECT SUM(total_price) AS order_total
                FROM order_details
                GROUP BY order_id ) t )
ORDER BY order_total DESC;

-- Q5. Show all products that were ordered at a unit price higher than
--     their catalog price.
SELECT DISTINCT p.product_id, p.product_name,
       p.price      AS catalog_price,
       od.unit_price AS ordered_price
FROM order_details od
JOIN products p ON p.product_id = od.product_id
WHERE od.unit_price > ( SELECT p2.price
                        FROM products p2
                        WHERE p2.product_id = od.product_id );

-- Q6. Find customers who placed orders in January 2025 but not in February 2025.
SELECT DISTINCT customer_id
FROM orders
WHERE order_date >= '2025-01-01' AND order_date < '2025-02-01'
  AND customer_id NOT IN ( SELECT customer_id
                           FROM orders
                           WHERE order_date >= '2025-02-01'
                             AND order_date <  '2025-03-01' );

-- Q7. Identify the top 3 product categories by revenue for the year 2024,
--     using a subquery inside the main query.
-- MySQL doesn't allow LIMIT directly inside IN (...), so the ranked
-- subquery is wrapped in a derived table first.
SELECT p.category,
       ROUND(SUM(od.total_price), 2) AS revenue_2024
FROM order_details od
JOIN orders  o ON o.order_id  = od.order_id
JOIN products p ON p.product_id = od.product_id
WHERE YEAR(o.order_date) = 2024
  AND p.category IN ( SELECT category
                      FROM ( SELECT p2.category
                             FROM order_details od2
                             JOIN orders  o2 ON o2.order_id  = od2.order_id
                             JOIN products p2 ON p2.product_id = od2.product_id
                             WHERE YEAR(o2.order_date) = 2024
                             GROUP BY p2.category
                             ORDER BY SUM(od2.total_price) DESC
                             LIMIT 3 ) top3 )
GROUP BY p.category
ORDER BY revenue_2024 DESC;
