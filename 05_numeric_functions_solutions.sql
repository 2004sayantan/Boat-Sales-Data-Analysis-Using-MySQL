-- ============================================================
-- 05. NUMERIC & AGGREGATED FUNCTIONS — SOLUTIONS
-- Dataset : boat_sales
-- ============================================================

-- Q1. Round the product price to the nearest whole number.
SELECT product_id, product_name, price,
       ROUND(price, 0) AS rounded_price
FROM products;

-- Q2. Return the ceiling of each unit price in order details.
SELECT order_id, product_id, unit_price,
       CEILING(unit_price) AS unit_price_ceiling
FROM order_details;

-- Q3. Return the floor of each total price in order details.
SELECT order_id, product_id, total_price,
       FLOOR(total_price) AS total_price_floor
FROM order_details;

-- Q4. Show the modulus when dividing customer age by 10.
-- age is DECIMAL(18,2); MOD works on decimals directly.
SELECT customer_id, age,
       MOD(age, 10) AS age_mod_10
FROM customers;

-- Q5. Generate a random number for every product record.
SELECT product_id, product_name,
       RAND() AS random_number
FROM products;

-- Q6. Calculate the square root of each product price.
SELECT product_id, product_name, price,
       SQRT(price) AS price_sqrt
FROM products;

-- Q7. Find the total quantity ordered across all order details.
SELECT SUM(quantity) AS total_quantity_ordered
FROM order_details;

-- Q8. Find the average discount percent across all orders.
SELECT ROUND(AVG(discount_percent), 2) AS avg_discount_percent
FROM order_details;

-- Q9. Return the maximum product price from products.
SELECT MAX(price) AS max_product_price
FROM products;

-- Q10. Return the minimum customer age from customers.
SELECT MIN(age) AS min_customer_age
FROM customers;
