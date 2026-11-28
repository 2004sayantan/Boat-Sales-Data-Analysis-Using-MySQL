-- ============================================================
-- 07. JOINS (INNER, LEFT, RIGHT, CROSS) — SOLUTIONS
-- Dataset : boat_sales
-- Note    : returns.order_detail_id is INT while
--           order_details.order_detail_id is DECIMAL(18,2)
--           -> CAST when joining returns to order_details.
-- ============================================================
-- Performance tip: returns.order_detail_id has no index by default.
-- For faster joins on larger data, run once:
--   CREATE INDEX ix_returns_od ON returns(order_detail_id);

-- Q1. Retrieve all orders along with the customer details. (INNER JOIN)
SELECT o.order_id, o.order_date, o.order_status,
       c.customer_id, c.first_name, c.last_name, c.city, c.state
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id;

-- Q2. Show all customers and their orders, including customers
--     who haven't placed any orders. (LEFT JOIN)
SELECT c.customer_id, c.first_name, c.last_name,
       o.order_id, o.order_date, o.order_status
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id;

-- Q3. Display all orders and their customer information, including
--     orders that don't have a matching customer record. (RIGHT JOIN)
SELECT c.customer_id, c.first_name, c.last_name,
       o.order_id, o.order_date, o.order_status
FROM customers c
RIGHT JOIN orders o ON o.customer_id = c.customer_id;

-- Q4. List all possible combinations of customers and products. (CROSS JOIN)
-- Warning: 12,000 customers x 379 products = 4.5M+ rows. LIMIT added for safety.
SELECT c.customer_id, c.first_name, p.product_id, p.product_name
FROM customers c
CROSS JOIN products p
LIMIT 100;

-- Q5. Retrieve order details along with product names.
SELECT od.order_id, od.product_id, p.product_name,
       od.quantity, od.unit_price, od.total_price
FROM order_details od
INNER JOIN products p ON p.product_id = od.product_id;

-- Q6. Show all products and the orders they appear in,
--     including products that have never been ordered. (LEFT JOIN)
SELECT p.product_id, p.product_name,
       od.order_id, od.quantity
FROM products p
LEFT JOIN order_details od ON od.product_id = p.product_id;

-- Q7. Return customer names and product names for each order placed.
SELECT o.order_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       p.product_name
FROM orders o
JOIN customers c      ON c.customer_id = o.customer_id
JOIN order_details od ON od.order_id   = o.order_id
JOIN products p       ON p.product_id  = od.product_id;

-- Q8. Find all orders with their shipping address and the product
--     category for each item in the order.
SELECT o.order_id, o.shipping_address, p.category
FROM orders o
JOIN order_details od ON od.order_id  = o.order_id
JOIN products p       ON p.product_id = od.product_id;

-- Q9. Display all returns with their corresponding order details
--     and product information.
SELECT r.return_id, r.return_date, r.reason, r.refund_status,
       od.order_id, od.quantity, od.total_price,
       p.product_id, p.product_name, p.brand
FROM returns r
JOIN order_details od ON CAST(od.order_detail_id AS SIGNED) = r.order_detail_id
JOIN products p       ON p.product_id = od.product_id;

-- Q10. For 2025, list customers with their orders and sort the results
--      by the most recent order date.
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       o.order_id, o.order_date, o.order_status
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE YEAR(o.order_date) = 2025
ORDER BY o.order_date DESC;

-- Q11. For each customer, show total orders and total quantity ordered.
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       COUNT(DISTINCT o.order_id) AS total_orders,
       COALESCE(SUM(od.quantity), 0) AS total_quantity
FROM customers c
LEFT JOIN orders o        ON o.customer_id = c.customer_id
LEFT JOIN order_details od ON od.order_id  = o.order_id
GROUP BY c.customer_id, customer_name
ORDER BY total_quantity DESC;

-- Q12. For each product, show total units sold and total revenue;
--      include products that have never been ordered.
SELECT p.product_id, p.product_name,
       COALESCE(SUM(od.quantity), 0)              AS total_units_sold,
       COALESCE(ROUND(SUM(od.total_price), 2), 0) AS total_revenue
FROM products p
LEFT JOIN order_details od ON od.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC;

-- Q13. For each month of a given year, show total orders and total returned
--      items; return only months where the return rate exceeds a chosen %.
SET @yr  := 2024;
SET @pct := 5;     -- return-rate threshold in %

SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
       COUNT(DISTINCT o.order_id)         AS total_orders,
       COUNT(DISTINCT r.return_id)        AS returned_items,
       ROUND(COUNT(DISTINCT r.return_id) * 100.0
             / COUNT(DISTINCT o.order_id), 2) AS return_rate_pct
FROM orders o
LEFT JOIN order_details od ON od.order_id = o.order_id
LEFT JOIN returns r        ON r.order_detail_id = CAST(od.order_detail_id AS SIGNED)
WHERE YEAR(o.order_date) = @yr
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
HAVING return_rate_pct > @pct
ORDER BY order_month;

-- Q14. For each customer, show their first-ever order date and the number
--      of products in that first order.
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       fo.first_order_date,
       COUNT(DISTINCT od.product_id) AS products_in_first_order
FROM customers c
JOIN ( SELECT customer_id, MIN(order_date) AS first_order_date
       FROM orders
       GROUP BY customer_id ) fo ON fo.customer_id = c.customer_id
JOIN orders o        ON o.customer_id = c.customer_id
                    AND o.order_date  = fo.first_order_date
JOIN order_details od ON od.order_id  = o.order_id
GROUP BY c.customer_id, customer_name, fo.first_order_date;

-- Q15. List orders placed on weekends with customer names and product
--      categories, sorted by order date and category.
SELECT o.order_id, o.order_date,
       DAYNAME(o.order_date) AS order_day,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       p.category
FROM orders o
JOIN customers c      ON c.customer_id = o.customer_id
JOIN order_details od ON od.order_id   = o.order_id
JOIN products p       ON p.product_id  = od.product_id
WHERE DAYOFWEEK(o.order_date) IN (1, 7)   -- 1 = Sunday, 7 = Saturday
ORDER BY o.order_date, p.category;
