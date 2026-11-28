-- ============================================================
-- 01. BASIC SELECT — SOLUTIONS
-- Dataset : boat_sales
-- Note    : customers.signup_date is stored as VARCHAR(50),
--           so we CAST it to DATE wherever date logic is needed.
-- ============================================================

-- Q1. List every record from the customers table.
SELECT *
FROM customers;

-- Q2. Show the unique states where customers are located, sorted alphabetically.
SELECT DISTINCT state
FROM customers
ORDER BY state;

-- Q3. Return the first 10 customers as they appear in the table.
SELECT *
FROM customers
LIMIT 10;

-- Q4. Find customers whose age is greater than 35.
SELECT *
FROM customers
WHERE age > 35;

-- Q5. List customers whose first name starts with the letter 'A'.
SELECT *
FROM customers
WHERE first_name LIKE 'A%';

-- Q6. Show customers whose email address uses the 'gmail.com' domain.
SELECT *
FROM customers
WHERE email LIKE '%@gmail.com';

-- Q7. Retrieve customers who registered in the year 2024.
-- signup_date is VARCHAR -> CAST to DATE before applying YEAR()
SELECT *
FROM customers
WHERE YEAR(CAST(signup_date AS DATE)) = 2024;

-- Q8. Return customers whose age is between 20 and 30 (inclusive).
SELECT *
FROM customers
WHERE age BETWEEN 20 AND 30;

-- Q9. List customers who live in any of these cities: Mumbai, New Delhi, Bengaluru, or Jaipur.
SELECT *
FROM customers
WHERE city IN ('Mumbai', 'New Delhi', 'Bengaluru', 'Jaipur');

-- Q10. List customers who do NOT live in these cities: Mumbai, New Delhi, Bengaluru, or Jaipur.
SELECT *
FROM customers
WHERE city NOT IN ('Mumbai', 'New Delhi', 'Bengaluru', 'Jaipur');

-- Q11. Show the 5 oldest customers, from oldest to youngest.
SELECT *
FROM customers
ORDER BY age DESC
LIMIT 5;

-- Q12. Show the 5 youngest customers, from youngest to oldest.
SELECT *
FROM customers
ORDER BY age ASC
LIMIT 5;

-- Q13. Find customers whose phone number starts with '9'.
-- phone is VARCHAR, so LIKE works directly.
SELECT *
FROM customers
WHERE phone LIKE '9%';

-- Q14. Return all orders placed in the year 2025.
-- order_date is a proper DATE column, no cast needed.
SELECT *
FROM orders
WHERE YEAR(order_date) = 2025;

-- Q15. List products priced between 10,000 and 50,000, ordered from highest to lowest price.
SELECT *
FROM products
WHERE price BETWEEN 10000 AND 50000
ORDER BY price DESC;
