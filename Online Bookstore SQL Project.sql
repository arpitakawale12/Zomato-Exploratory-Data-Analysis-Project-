-- Database: Online_Bookstore

-- DROP DATABASE IF EXISTS "Online_Bookstore";

CREATE DATABASE "Online_Bookstore"
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    LC_COLLATE = 'English_India.1252'
    LC_CTYPE = 'English_India.1252'
    LOCALE_PROVIDER = 'libc'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1
    IS_TEMPLATE = False;


-- Create Tables
DROP TABLE IF EXISTS Books;
CREATE TABLE Books (
	Book_Id SERIAL PRIMARY KEY,
	Title VARCHAR (100),
	Author VARCHAR (100),
	Genre VARCHAR (50),
	Published_Year INT,
	Price NUMERIC (10,2),
	Stock INT
);

DROP TABLE IF EXISTS Customers;
CREATE TABLE Customers (
	Customer_ID SERIAL PRIMARY KEY,
	Name VARCHAR (100),
	Email VARCHAR (100),
	Phone VARCHAR(15),
	City VARCHAR (100),
	Country VARCHAR (100)
);

DROP TABLE IF EXISTS Orders;
CREATE TABLE Orders (
	Order_ID SERIAL PRIMARY KEY,
	Customer_ID INT REFERENCES Customers (Customer_ID),
	Book_ID INT REFERENCES Books (Book_ID),
	Order_Date DATE,
	Quantity INT,
	Total_Amount NUMERIC (10,2)
);

SELECT * FROM Books;
SELECT * FROM Customers;
SELECT * FROM Orders;

-- BASIC QUESTIONS

-- 1. Retrive all Books in the "Fiction" Genre:
SELECT * FROM Books
WHERE genre='Fiction'; 

-- 2. Find Books Published After the year 1950:
SELECT * FROM Books
WHERE published_year>1950;

-- 3. list All Customers From Canada:
SELECT * FROM Customers
WHERE country = 'Canada';

-- 4. Show Orders Placed in November 2023:
SELECT * FROM Orders
WHERE order_date BETWEEN '2023-11-01' AND '2023-11-30';

-- 5. Retrive the total stock of books available:
SELECT SUM(stock) AS Total_stock
FROM Books;

-- 6. Find The details of the most expensive books:
SELECT * FROM Books
ORDER BY price DESC
LIMIT 1;

-- 7. Show all customers who ordered more than 1 quantity of a books:
SELECT  COUNT(order_id) FROM Orders 
WHERE quantity >1;

-- 8. Retrive all orders where the total amount exceeds $20:
SELECT * FROM Orders
WHERE total_amount >20;

-- 9. List all Genres available in Books tables:
SELECT DISTINCT genre FROM Books;

-- 10. Find The Book with lowest stock:
SELECT * FROM Books
ORDER BY stock;

-- 11.Calculate the total revenue generate from all orders:
SELECT SUM(total_amount) AS revenue FROM Orders;

-- ADVANCE QUESTIONS

-- 1. Retrive the total number of books sold for each genre:
SELECT * FROM Orders;

SELECT b.Genre, SUM (o.Quantity) AS Total_Books_Sold
FROM Orders o
JOIN Books b ON o.book_id = b.book_id
GROUP BY b.Genre;

-- 2. Find the average price of books in the 'Fantasy' genre:
SELECT AVG(price) AS avg_price
From Books
WHERE Genre = 'Fantasy';

-- 3. List customers who have placed at least 2 orders:
SELECT o.customer_id, c.name, COUNT(o.order_id) 
FROM Orders o
JOIN Customers c ON c.customer_id= o.customer_id
GROUP BY o.customer_id , c.name
HAVING COUNT(order_id)>=2;

-- 4. Find the most frequently Ordered book:
SELECT o.book_id,b.title, COUNT(o.order_id) AS ORDER_COUNT
FROM Orders o
JOIN Books b ON b.book_id = o.book_id
GROUP BY o.book_id, b.title
ORDER BY ORDER_COUNT DESC
LIMIT 1;

-- 5. Show the top 3 most expensive books of 'Fantasy' Genre:
SELECT title, price FROM Books
WHERE Genre = 'Fantasy'
ORDER BY price DESC
LIMIT 3;

-- 6. Retrive the total quantity of books sold by each author:
SELECT b.author, SUM (o.quantity) AS TOTAL_BOOKS_SOLD
FROM Orders o
JOIN Books b ON b.book_id = o.book_id
GROUP BY b.author;

-- 7. List the cities where customers who spent over $30 are located:
SELECT DISTINCT c.city,total_amount
FROM Orders o
JOIN customers c ON c.customer_id =c.customer_id
WHERE o.total_amount >30;

-- 8. Find the customer who spent the most on orders:
SELECT c.customer_id, c.name, SUM(o.total_amount) AS TOTAL_SPENT
FROM Orders o
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY TOTAL_SPENT DESC
LIMIT 1;

-- 9. Calculate the stock remaining after fulfilling all orders:
SELECT b.book_id, b.title, b.stock, COALESCE (SUM(o.quantity),0) AS order_quantity,
	b.stock - COALESCE (SUM(o.quantity),0) AS remaining_order
FROM Books b
LEFT JOIN Orders o ON b.book_id=o.book_id
GROUP BY b.book_id 
ORDER BY b.book_id;
