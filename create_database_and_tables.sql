-- Boat Sales Data Analysis using MySQL
-- Create and select the database first.
CREATE DATABASE IF NOT EXISTS boat_sales;
USE boat_sales;

DROP TABLE IF EXISTS returns;
DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  customer_id INT PRIMARY KEY, first_name VARCHAR(50), last_name VARCHAR(50),
  email VARCHAR(150), phone VARCHAR(20), age INT, city VARCHAR(60),
  state VARCHAR(60), signup_date VARCHAR(50)
);
CREATE TABLE products (
  product_id INT PRIMARY KEY, product_name VARCHAR(150), brand VARCHAR(80),
  category VARCHAR(80), sub_category VARCHAR(100), price DECIMAL(12,2)
);
CREATE TABLE orders (
  order_id INT PRIMARY KEY, customer_id INT, order_date DATE,
  shipped_date DATE NULL, delivery_date DATE NULL,
  order_status VARCHAR(30), shipping_address VARCHAR(250), payment_method VARCHAR(50),
  CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE TABLE order_details (
  order_detail_id DECIMAL(18,2) PRIMARY KEY, order_id INT, product_id INT,
  quantity INT, unit_price DECIMAL(12,2), discount_percent DECIMAL(5,2),
  total_price DECIMAL(14,2),
  CONSTRAINT fk_details_order FOREIGN KEY (order_id) REFERENCES orders(order_id),
  CONSTRAINT fk_details_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE returns (
  return_id INT PRIMARY KEY, order_detail_id INT, return_date DATE,
  reason VARCHAR(100), refund_status VARCHAR(30)
);

-- Optional index used by some join exercises.
CREATE INDEX ix_returns_od ON returns(order_detail_id);

-- Import the five CSV files using MySQL Workbench Table Data Import Wizard.
-- Import order: customers, products, orders, order_details, returns.
