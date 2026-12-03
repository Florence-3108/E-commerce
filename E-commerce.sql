CREATE DATABASE EcommerceDB;
USE EcommerceDB;

CREATE TABLE Categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    category_id INT,
    price DECIMAL(10,2),
    stock_quantity INT,
    added_date DATE,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    email VARCHAR(100),
    phone_number VARCHAR(15),
    address VARCHAR(255),
    registration_date DATE
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    status ENUM('Pending','Shipped','Delivered','Cancelled'),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Order_Items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    subtotal DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

CREATE TABLE Payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    payment_date DATE,
    payment_method ENUM('Credit Card','PayPal','UPI'),
    payment_status ENUM('Paid','Pending','Failed'),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);

CREATE TABLE Shipping (
    shipping_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    shipping_date DATE,
    delivery_date DATE,
    shipping_status ENUM('Dispatched','In Transit','Delivered'),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);

INSERT INTO Categories (category_name)
VALUES ('Electronics'),('Clothing'),('Books');

INSERT INTO Products (name,category_id,price,stock_quantity,added_date)
VALUES
('Laptop',1,55000,600,'2026-01-01'),
('Mobile',1,25000,300,'2026-01-02'),
('Shirt',2,1200,150,'2026-01-03'),
('Book',3,500,100,'2026-01-04'),
('Headphones',1,2000,50,'2026-01-05');

INSERT INTO Customers (name,email,phone_number,address,registration_date)
VALUES
('Rahul','rahul@gmail.com','9876543210','Rajkot','2023-01-10'),
('Priya','priya@gmail.com','9876543211','Ahmedabad','2024-05-15'),
('Amit','amit@gmail.com','9876543212','Surat','2022-08-20'),
('Neha',NULL,'9876543213','Rajkot','2025-02-10'),
('Riya','riya@gmail.com','9876543214','Gondal','2023-06-15');

INSERT INTO Orders (customer_id,order_date,total_amount,status)
VALUES
(1,'2026-01-10',55000,'Pending'),
(2,'2026-02-15',25000,'Shipped'),
(1,'2026-03-10',12000,'Delivered'),
(3,'2026-04-05',60000,'Delivered'),
(4,'2026-05-15',500,'Cancelled'),
(2,'2026-06-10',2000,'Pending');

INSERT INTO Order_Items (order_id,product_id,quantity,subtotal)
VALUES
(1,1,1,55000),
(2,2,1,25000),
(3,3,10,12000),
(4,1,1,55000),
(4,5,2,4000),
(5,4,1,500),
(6,5,1,2000);

INSERT INTO Payments (order_id,payment_date,payment_method,payment_status)
VALUES
(1,'2026-01-10','UPI','Paid'),
(2,'2026-02-15','Credit Card','Paid'),
(3,'2026-03-10','PayPal','Paid'),
(4,'2026-04-05','UPI','Paid'),
(5,'2026-05-15','UPI','Failed'),
(6,'2026-06-10','UPI','Pending');

INSERT INTO Shipping (order_id,shipping_date,delivery_date,shipping_status)
VALUES
(2,'2026-02-16',NULL,'In Transit'),
(3,'2026-03-11','2026-03-14','Delivered'),
(4,'2026-04-06','2026-04-09','Delivered');

INSERT INTO Products (name,category_id,price,stock_quantity,added_date)
VALUES ('Keyboard',1,1500,40,CURDATE());

UPDATE Products
SET stock_quantity = stock_quantity - 2
WHERE product_id = 1;

DELETE FROM Orders
WHERE status = 'Cancelled'
AND order_date < DATE_SUB(CURDATE(),INTERVAL 30 DAY);

SELECT * FROM Orders
WHERE order_date >= DATE_SUB(CURDATE(),INTERVAL 6 MONTH);

SELECT * FROM Products
ORDER BY price DESC
LIMIT 5;

SELECT customer_id,COUNT(*) AS total_orders
FROM Orders
GROUP BY customer_id
HAVING COUNT(*) > 3;

SELECT o.*
FROM Orders o
JOIN Payments p ON o.order_id = p.order_id
WHERE o.status = 'Pending'
AND p.payment_status = 'Paid';

SELECT * FROM Products
WHERE NOT stock_quantity = 0;

SELECT DISTINCT c.*
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
WHERE c.registration_date >= '2023-01-01'
OR o.total_amount > 10000;

SELECT * FROM Products
ORDER BY price DESC;

SELECT customer_id,COUNT(*) AS total_orders
FROM Orders
GROUP BY customer_id;

SELECT c.category_name,SUM(oi.subtotal) AS total_revenue
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
JOIN Order_Items oi ON p.product_id = oi.product_id
GROUP BY c.category_id,c.category_name;

SELECT SUM(total_amount) AS total_revenue
FROM Orders;

SELECT p.name,SUM(oi.quantity) AS total_sold
FROM Products p
JOIN Order_Items oi ON p.product_id = oi.product_id
GROUP BY p.product_id,p.name
ORDER BY total_sold DESC
LIMIT 1;

SELECT AVG(total_amount) AS average_order_value
FROM Orders;

SELECT MAX(price) AS maximum_price,
       MIN(price) AS minimum_price,
       COUNT(*) AS total_products
FROM Products;

SELECT * FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id;

SELECT * FROM Order_Items oi
JOIN Products p ON oi.product_id = p.product_id;

SELECT * FROM Payments p
JOIN Orders o ON p.order_id = o.order_id;

SELECT p.name,c.category_name
FROM Products p
INNER JOIN Categories c
ON p.category_id = c.category_id;

SELECT o.order_id,c.name,o.total_amount
FROM Orders o
LEFT JOIN Customers c
ON o.customer_id = c.customer_id;

SELECT o.order_id,o.status
FROM Shipping s
RIGHT JOIN Orders o
ON s.order_id = o.order_id
WHERE s.shipping_id IS NULL;

SELECT c.customer_id,c.name,o.order_id
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id

UNION

SELECT c.customer_id,c.name,o.order_id
FROM Customers c
RIGHT JOIN Orders o ON c.customer_id = o.customer_id;

SELECT c.*
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

SELECT *
FROM Orders
WHERE customer_id IN (
    SELECT customer_id
    FROM Customers
    WHERE registration_date >= '2023-01-01'
);

SELECT c.customer_id,c.name,
       SUM(o.total_amount) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id,c.name
ORDER BY total_spent DESC
LIMIT 1;

SELECT *
FROM Products
WHERE product_id NOT IN (
    SELECT product_id FROM Order_Items
);

SELECT MONTH(order_date) AS order_month,
       COUNT(*) AS total_orders
FROM Orders
GROUP BY MONTH(order_date);

SELECT shipping_id,
       DATEDIFF(delivery_date,shipping_date) AS delivery_days
FROM Shipping
WHERE delivery_date IS NOT NULL;

SELECT order_id,
       DATE_FORMAT(order_date,'%d-%m-%Y') AS formatted_date
FROM Orders;

SELECT UPPER(name) AS product_name
FROM Products;

SELECT TRIM(name) AS customer_name
FROM Customers;

SELECT name,
       COALESCE(NULLIF(TRIM(email),''),'Not Provided') AS email
FROM Customers;

SELECT customer_id,total_spending,
       RANK() OVER (ORDER BY total_spending DESC) AS customer_rank
FROM (
    SELECT customer_id,SUM(total_amount) AS total_spending
    FROM Orders
    GROUP BY customer_id
) AS customer_spending;

SELECT order_month,monthly_revenue,
       SUM(monthly_revenue) OVER (
           ORDER BY order_month
       ) AS cumulative_revenue
FROM (
    SELECT DATE_FORMAT(order_date,'%Y-%m') AS order_month,
           SUM(total_amount) AS monthly_revenue
    FROM Orders
    GROUP BY DATE_FORMAT(order_date,'%Y-%m')
) AS monthly_data;

SELECT order_id,order_date,total_amount,
       SUM(total_amount) OVER (
           ORDER BY order_date,order_id
       ) AS running_total
FROM Orders;

SELECT c.customer_id,c.name,
       COALESCE(SUM(o.total_amount),0) AS total_spent,
       CASE
           WHEN COALESCE(SUM(o.total_amount),0) > 50000
               THEN 'Gold'
           WHEN COALESCE(SUM(o.total_amount),0) >= 20000
               THEN 'Silver'
           ELSE 'Bronze'
       END AS Loyalty_Status
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id,c.name;

SELECT p.product_id,p.name,
       COALESCE(SUM(oi.quantity),0) AS total_sold,
       CASE
           WHEN COALESCE(SUM(oi.quantity),0) > 500
               THEN 'Best Seller'
           WHEN COALESCE(SUM(oi.quantity),0) BETWEEN 200 AND 500
               THEN 'Popular'
           ELSE 'Regular'
       END AS product_category
FROM Products p
LEFT JOIN Order_Items oi ON p.product_id = oi.product_id
GROUP BY p.product_id,p.name;

SHOW TABLES;
SELECT * FROM Categories;
SELECT * FROM Products;
SELECT * FROM Customers;
SELECT * FROM Orders;
SELECT * FROM Order_Items;
SELECT * FROM Payments;
SELECT * FROM Shipping;