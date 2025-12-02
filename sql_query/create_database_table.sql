CREATE DATABASE Ecommerce;

-- create products table
CREATE TABLE products (
	product_id INT PRIMARY KEY,
    category VARCHAR(50),
    product_name VARCHAR(100) NOT NULL,
    price_usd DECIMAL(10,2),
    cost_usd DECIMAL(10,2),
    margin_usd DECIMAL(10,2)
);

-- create customers table
CREATE TABLE customers (
	customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    country VARCHAR(50),
    age INT,
    signup_date DATE,
    marketing_opt_in TINYINT(1)
);

-- create orders table
CREATE TABLE orders (
	order_id INT PRIMARY KEY,
    customer_id INT,
    order_time DATETIME,
    payment_method VARCHAR(50),
    discount_pct INT,
    subtotal_usd DECIMAL(10,2),
    total_usd DECIMAL(10,2),
	country VARCHAR(50),
	device VARCHAR(50),
    source_order VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- create order items table
CREATE TABLE order_items (
	order_items_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    unit_price_usd DECIMAL(10,2),
    quantity INT,
    line_total_usd DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

SELECT * FROM products LIMIT 50;
SELECT * FROM customers LIMIT 50;
SELECT * FROM orders LIMIT 50;
SELECT * FROM order_items LIMIT 50;