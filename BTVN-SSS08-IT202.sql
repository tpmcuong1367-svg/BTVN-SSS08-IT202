CREATE DATABASE SalesManagement;
USE SalesManagement;

CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(200) NOT NULL,
    price DECIMAL(15, 2) NOT NULL CHECK (price > 0),
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    gender TINYINT CHECK (gender IN (0, 1)), -- 0: Nữ, 1: Nam
    birthday DATE
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(15, 2) DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(15, 2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Category (category_name) VALUES ('Điện tử'), ('Gia dụng'), ('Thời trang'), ('Sách'), ('Thực phẩm');


INSERT INTO Product (product_name, price, category_id) VALUES 
('iPhone 15', 25000000, 1), ('Tủ lạnh Samsung', 12000000, 2), 
('Áo sơ mi', 350000, 3), ('Macbook M3', 45000000, 1), 
('Sữa tươi', 25000, 5), ('Máy hút bụi', 5000000, 2);

INSERT INTO Customer (full_name, email, gender, birthday) VALUES 
('Nguyễn Văn A', 'ana@gmail.com', 1, '2000-05-10'),
('Trần Thị B', 'bti@gmail.com', 0, '1995-12-20'),
('Lê Văn C', 'cle@gmail.com', 1, '2005-01-15'),
('Phạm Thị D', 'dpham@gmail.com', 0, '2008-08-08'),
('Hoàng Văn E', 'ehoang@gmail.com', 1, '1990-03-30');


INSERT INTO Orders (customer_id, order_date, total_amount) VALUES (1, NOW(), 25000000), (2, NOW(), 375000);
INSERT INTO Order_Detail (order_id, product_id, quantity, unit_price) VALUES (1, 1, 1, 25000000), (2, 3, 1, 350000), (2, 5, 1, 25000);


UPDATE Product SET price = 24000000 WHERE product_name = 'iPhone 15';
UPDATE Customer SET email = 'new_ana@gmail.com' WHERE customer_id = 1;
DELETE FROM Order_Detail WHERE order_id = 2 AND product_id = 5;


SELECT full_name, email, 
    CASE 
        WHEN gender = 1 THEN 'Nam' 
        WHEN gender = 0 THEN 'Nữ' 
        ELSE 'Khác' 
    END AS gender_text
FROM Customer;

SELECT full_name, (YEAR(NOW()) - YEAR(birthday)) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT o.order_id, o.order_date, c.full_name, o.total_amount
FROM Orders o
INNER JOIN Customer c ON o.customer_id = c.customer_id;

SELECT c.category_name, COUNT(p.product_id) AS product_count
FROM Category c
JOIN Product p ON c.category_id = p.category_id
GROUP BY c.category_name
HAVING product_count >= 2;

SELECT * FROM Product 
WHERE price > (SELECT AVG(price) FROM Product);

SELECT * FROM Customer 
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Orders);

SELECT c.category_name, SUM(od.quantity * od.unit_price) AS total_revenue
FROM Category c
JOIN Product p ON c.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
GROUP BY c.category_name
HAVING total_revenue > (
    SELECT AVG(revenue) * 1.2 
    FROM (SELECT SUM(quantity * unit_price) AS revenue FROM Order_Detail od2 
          JOIN Product p2 ON od2.product_id = p2.product_id 
          GROUP BY p2.category_id) AS sub
);

SELECT p1.product_name, p1.price, p1.category_id
FROM Product p1
WHERE p1.price = (
    SELECT MAX(p2.price) 
    FROM Product p2 
    WHERE p2.category_id = p1.category_id
);

SELECT full_name FROM Customer
WHERE customer_id IN (
    SELECT customer_id FROM Orders
    WHERE order_id IN (
        SELECT order_id FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id FROM Product
            WHERE category_id IN (
                SELECT category_id FROM Category WHERE category_name = 'Điện tử'
            )
        )
    )
);
