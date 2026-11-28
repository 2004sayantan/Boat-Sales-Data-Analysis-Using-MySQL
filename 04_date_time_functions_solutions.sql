-- ============================================================
-- 04. DATE / TIME FUNCTIONS — SOLUTIONS
-- Dataset : boat_sales
-- Note    : customers.signup_date is VARCHAR(50) — always CAST
--           it to DATE before using any date function on it.
--           orders.order_date / shipped_date / delivery_date
--           are proper DATE columns.
-- ============================================================

-- Q1. Display the year of each customer's signup date.
SELECT customer_id, signup_date,
       YEAR(CAST(signup_date AS DATE)) AS signup_year
FROM customers;

-- Q2. Show the month name of each order date.
SELECT order_id, order_date,
       MONTHNAME(order_date) AS order_month_name
FROM orders;

-- Q3. Find customers who signed up in the last 6 months.
SELECT *
FROM customers
WHERE CAST(signup_date AS DATE) >= CURDATE() - INTERVAL 6 MONTH;

-- Q4. Calculate the number of days between order date and delivery date.
SELECT order_id, order_date, delivery_date,
       DATEDIFF(delivery_date, order_date) AS days_to_deliver
FROM orders;

-- Q5. Extract the weekday name of shipped dates.
SELECT order_id, shipped_date,
       DAYNAME(shipped_date) AS shipped_weekday
FROM orders
WHERE shipped_date IS NOT NULL;

-- Q6. Show all orders placed in February (any year).
SELECT *
FROM orders
WHERE MONTH(order_date) = 2;

-- Q7. Add 7 days to each order date and display the result.
SELECT order_id, order_date,
       DATE_ADD(order_date, INTERVAL 7 DAY) AS order_date_plus_7
FROM orders;

-- Q8. Find customers who signed up on a weekend.
-- DAYOFWEEK(): 1 = Sunday, 7 = Saturday
SELECT *
FROM customers
WHERE DAYOFWEEK(CAST(signup_date AS DATE)) IN (1, 7);

-- Q9. Calculate the age of each order (difference between today's date and order date).
SELECT order_id, order_date,
       DATEDIFF(CURDATE(), order_date) AS order_age_days
FROM orders;

-- Q10. Return the year and quarter for each order date.
SELECT order_id, order_date,
       YEAR(order_date)    AS order_year,
       QUARTER(order_date) AS order_quarter
FROM orders;
