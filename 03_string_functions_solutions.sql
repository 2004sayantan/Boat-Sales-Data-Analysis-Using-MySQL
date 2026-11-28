-- ============================================================
-- 03. STRING FUNCTIONS — SOLUTIONS
-- Dataset : boat_sales
-- ============================================================

-- Q1. Convert all customer first names to uppercase.
SELECT customer_id, first_name, UPPER(first_name) AS first_name_upper
FROM customers;

-- Q2. Show the length of each customer's last name.
SELECT customer_id, last_name, LENGTH(last_name) AS last_name_length
FROM customers;
-- Note: LENGTH() counts bytes; for multi-byte characters use CHAR_LENGTH().

-- Q3. Extract the first 3 letters of each customer's city.
SELECT customer_id, city, LEFT(city, 3) AS city_short
FROM customers;

-- Q4. Concatenate first name and last name into a single field.
SELECT customer_id,
       CONCAT(first_name, ' ', last_name) AS full_name
FROM customers;

-- Q5. Replace "gmail" with "outlook" in customer email addresses.
SELECT customer_id, email,
       REPLACE(email, 'gmail', 'outlook') AS updated_email
FROM customers;

-- Q6. Find the position of "@" in each customer email.
SELECT customer_id, email,
       LOCATE('@', email) AS at_position
FROM customers;

-- Q7. Trim spaces from the beginning and end of customer first names.
SELECT customer_id,
       TRIM(first_name) AS trimmed_first_name
FROM customers;

-- Q8. Reverse the customer's last name.
SELECT customer_id, last_name,
       REVERSE(last_name) AS reversed_last_name
FROM customers;

-- Q9. Show customers whose city name length is more than 6 characters.
SELECT *
FROM customers
WHERE CHAR_LENGTH(city) > 6;

-- Q10. Return only the domain part of customer email addresses (everything after "@").
SELECT customer_id, email,
       SUBSTRING_INDEX(email, '@', -1) AS email_domain
FROM customers;
