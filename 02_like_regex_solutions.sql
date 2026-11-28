-- ============================================================
-- 02. PATTERNS — LIKE & REGEXP — SOLUTIONS
-- Dataset : boat_sales
-- ============================================================

-- Q1. Find all customers whose first name starts with the letter "A".
SELECT *
FROM customers
WHERE first_name LIKE 'A%';

-- Q2. Retrieve customers whose last name ends with "an".
SELECT *
FROM customers
WHERE last_name LIKE '%an';

-- Q3. List customers whose email contains the word "gmail".
SELECT *
FROM customers
WHERE email LIKE '%gmail%';

-- Q4. Show customers whose phone number begins with "98".
SELECT *
FROM customers
WHERE phone LIKE '98%';

-- Q5. Return customers whose city name has "pur" anywhere in it.
SELECT *
FROM customers
WHERE city LIKE '%pur%';

-- Q6. Find customers whose first name is exactly 5 characters long.
-- LIKE version: five underscores. (Could also use LENGTH(first_name) = 5)
SELECT *
FROM customers
WHERE first_name LIKE '_____';

-- Q7. Retrieve customers whose email ends with "yahoo.com".
SELECT *
FROM customers
WHERE email LIKE '%yahoo.com';

-- Q8. List customers whose first name starts with a vowel (A, E, I, O, U).
SELECT *
FROM customers
WHERE first_name REGEXP '^[AEIOU]';

-- Q9. Find customers whose last name contains a double letter (like "ss" or "tt").
-- (.)\\1 -> any character followed by the same character again.
SELECT *
FROM customers
WHERE last_name REGEXP '(.)\\1';

-- Q10. Return customers whose phone number does not contain the digit "0".
SELECT *
FROM customers
WHERE phone NOT LIKE '%0%';
-- RegEx alternative:
-- WHERE phone REGEXP '^[1-9]+$';
