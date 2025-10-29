CREATE DATABASE amazon_db;
USE amazon_db;

CREATE TABLE users (
user_id INT PRIMARY KEY AUTO_INCREMENT,
user_name VARCHAR(100) NOT NULL,
email VARCHAR (150) UNIQUE NOT NULL,
registered_date TIMESTAMP NOT NULL,
membership ENUM ('Basic','Prime') DEFAULT('Basic')
);

CREATE TABLE products(
product_id INT PRIMARY KEY AUTO_INCREMENT,
product_name VARCHAR(200) NOT NULL,
price DECIMAL (10,2) NOT NULL,
category VARCHAR (100) NOT NULL,
stock INT NOT NULL
);

CREATE TABLE orders(
order_id INT PRIMARY KEY AUTO_INCREMENT,
user_id INT, 
FOREIGN KEY(USER_ID) REFERENCES users(user_id),
order_date TIMESTAMP NOT NULL,
total_amount DECIMAL(10, 2) NOT NULL
);

CREATE TABLE order_details(
order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
order_id INT,
FOREIGN KEY (order_id) REFERENCES orders(order_id),
product_id INT,
FOREIGN KEY (product_id) REFERENCES products(product_id),
quantity int NOT NULL
);

INSERT INTO users (user_name, email, registered_date, membership) 
VALUES
 ('Alice Johnson', 'alice.j@example.com', '2024-01-15', 'Prime'),
 ('Bob Smith', 'bob.s@example.com', '2024-02-01', 'Basic'),
 ('Charlie Brown', 'charlie.b@example.com', '2024-03-10', 'Prime'),
 ('Daisy Ridley', 'daisy.r@example.com', '2024-04-12', 'Basic');
 
 INSERT INTO products(product_name, price, category, stock) 
 VALUES
 ('Echo Dot', 49.99, 'Electronics', 120),
 ('Kindle Paperwhite', 129.99, 'Books', 50),
 ('Fire Stick', 39.99, 'Electronics', 80),
 ('Yoga Mat', 19.99, 'Fitness', 200),
 ('Wireless Mouse', 24.99, 'Electronics', 150);
 
  INSERT INTO orders (user_id, order_date, total_amount)
  VALUES
  (1, '2024-05-01', 79.98),
  (2, '2024-05-03', 129.99),
  (1, '2024-05-04', 49.99),
  (3, '2024-05-05', 24.99);
  
INSERT INTO order_details (order_id, product_id, quantity)
VALUES
 (1, 1, 2),
 (2, 2, 1),
 (3, 1, 1),
 (4, 5, 1);
 
 SELECT * FROM users;
 SELECT * FROM products;
 SELECT * FROM orders;
 SELECT * FROM order_details;
 
 -- 1. USER PURCHASED ABOVE $80
 SELECT *
 FROM orders
 WHERE total_amount>=80;
 
 SELECT 
 u.user_id,
 u.user_name,
 SUM(o.total_amount) as total_spent
 FROM
 users u
 JOIN orders o
 ON u.user_id=o.user_id
 GROUP BY
 u.user_id,u.user_name
 HAVING total_spent>=80;

 -- 2. retrive 280 days order data with user name
 SELECT
 o.order_id,
 o.order_date,
 u.user_id,
 u.email,
 o.total_amount
 FROM orders o
 join users u on u.user_id=o.user_id
 WHERE o.order_date<= curdate() - interval 280 DAY;
 
-- 3. Average product price of each category
SELECT 
category,
AVG(price) as avg_price
FROM products
GROUP BY category;


-- 4. Customers for Electronics
 SELECT 
 u.user_id,
 u.user_name,
 o.user_id,
 o.order_id,
 od.product_id,
 p.product_id,
 p.category
 FROM users u
 JOIN orders o on u.user_id=o.user_id
 JOIN order_details od on o.order_id=od.order_id
 join products p on p.product_id=od.product_id
 WHERE category='Electronics';
 
 -- 5. revenue from each product
 SELECT p.product_id,
 p.price,
 p.category,
 SUM(od.quantity) as total_qty,
 SUM(od.quantity*p.price) as revenue
 FROM products p
 JOIN order_details od ON od.product_id=p.product_id
 GROUP BY p.product_id;
 
 SET SQL_SAFE_UPDATES=0;
 -- 6. update price of books
 ALTER TABLE products MODIFY price DECIMAL(10,2);
 UPDATE 
	products
 SET
	price= price*1.10
 WHERE 
	category='Books';
 
-- 7. Deleting orders placed before 2020
DELETE FROM
orders
WHERE order_date< '2020-01-01';

-- 8. Orders on '2024-05-01'
SELECT od.order_id,
od.product_id,
od.quantity,
o.user_id, o.order_date,
u.user_name as customer_name,u.user_id as customer_id
FROM order_details od
JOIN orders o ON o.order_id=od.order_id
JOIN users u on u.user_id=o.user_id
WHERE o.order_date='2024-05-01';

-- 9. Customers and their orders
SELECT u.user_name as customer_name,
GROUP_CONCAT(o.order_id) as order_ids, 
COUNT(o.order_id) as total_qty
FROM users u
LEFT JOIN orders o on u.user_id=o.user_id
GROUP BY u.user_id;

-- 10. Average rating of electonic products

-- 11. list of customers who bought more than 1 product
SELECT u.user_name as customer_name,
GROUP_CONCAT(o.order_id) as order_ids, 
COUNT(o.order_id) as total_qty
FROM users u
LEFT JOIN orders o on u.user_id=o.user_id
GROUP BY u.user_id
HAVING total_qty>=2;

-- 12. Revenue of each category
SELECT p.category,
SUM(od.quantity*p.price) as revenue
FROM products p 
JOIN order_details od on od.product_id=p.product_id
GROUP BY p.category;
 