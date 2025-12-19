use classicmodels;
-- Part 1: Basic Exploration
-- 1 List all customers from USA.
SELECT customerName,country 
FROM customers
WHERE country = 'USA' ; 

-- 2 Show all products where stock is less than 500 units.
SELECT productName,quantityinstock
FROM products
WHERE quantityinstock < 500;

-- 3 Find employees working in the Paris office.
SELECT e.employeeNumber, e.firstName, e.lastName, e.jobtitle, o.city
FROM employees e
JOIN offices o ON e.officecode = o.officecode
WHERE o.city = 'paris';

-- 4 Get orders with status = 'Cancelled'.
SELECT orderNumber, status
FROM orders
WHERE status = 'cancelled';

-- 5 List all customers whose credit limit > 100000.
SELECT customerNumber, customerName, creditLimit
FROM customers
WHERE creditlimit > 100000 ;

 -- 6 Find customers who have no assigned sales representative.
 SELECT customerName, salesRepEmployeeNumber
 FROM customers
 WHERE salesRepEmployeeNumber is null;
 
 -- 7 Show all orders placed in 2004.
 SELECT orderNumber, orderDate
 FROM orders
 WHERE YEAR(orderDate)= 2004;
 
 -- Part 2: Joins Practice
-- 1 Show all orders along with the customer name.
SELECT o.orderNumber, o.orderDate, c.customerName
FROM orders o 
JOIN customers c ON o.customerNumber = c.customerNumber;

-- 2 Show each customer with their sales representative’s name.
SELECT c.customerName,
CONCAT(e.firstname, e.lastName) AS salesRepName
From customers c
JOIN employees e ON c.salesRepEmployeeNumber = e.employeeNumber;

-- 3 Find all employees and the office city they work in.
SELECT e.employeeNumber,e.lastName,e.firstName,o.city
AS officecity
FROM employees e
JOIN offices o
ON e.officecode=o.officecode;

-- 4 Show each order with its ordered products and quantities.
SELECT o.orderNumber,p.productName,od.quantityOrdered
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN products p ON od.productCode = p.productCode;

-- 5 List all payments with customer name and country.
SELECT p.paymentDate,p.amount,
 c.customerName,c.country
FROM payments p
JOIN customers c
ON  p.customernumber = c.customerNumber;

-- 6 Show all customers who have never placed an order.
SELECT c.customerNumber,c.customerName
FROM customers c
LEFT JOIN orders o
ON c.customerNumber = o.customerNumber
WHERE o.orderNumber IS NULL;

-- 7 Find employees who don’t manage anyone.
SELECT e.employeeNumber,e.firstName,e.lastName,e.jobTitle
FROM employees e
LEFT JOIN employees m
ON e.employeeNumber = m.reportsTo
WHERE m.employeeNumber IS NULL;

-- Part 3: Aggregates & Grouping
-- 1 Count how many customers each country has
SELECT country,count(*) as total_customer
FROM customers
GROUP BY country;

-- 2 Find the total sales amount for each customer.
SELECT  c.customerName,round(sum(p.amount))AS total_buying
FROM customers c
JOIN payments p
ON c.customerNumber=p.customerNumber
GROUP BY p.customerNumber;

-- 3 Show the average credit limit per country.
SELECT country,ROUND(AVG(creditLimit)) AS avgCreditLimit
FROM customers
GROUP BY country
ORDER BY avgCreditLimit DESC;

    
-- 4 Find the maximum payment amount per customer.
SELECT c.customerName,round(max(p.amount)) 
FROM payments p
JOIN customers c
ON p.customerNumber=c.customerNumber
GROUP BY c.customerName;

-- 5 Count the number of products in each product line.
SELECT productLine,count(productName) AS total_product
FROM products 
GROUP BY productLine;

-- 6 Find which employee manages the most customers.
SELECT  salesRepEmployeeNumber,count(customerNumber) AS total_customers
FROM customers 
GROUP BY salesRepEmployeeNumber;

-- 7 Get the monthly sales totals for 2004.
SELECT YEAR(o.orderDate) AS orderYear,MONTH(o.orderDate) AS orderMonth,SUM(od.quantityOrdered * od.priceEach) AS monthlySales
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
WHERE YEAR(o.orderDate) = 2004
GROUP BY YEAR(o.orderDate), MONTH(o.orderDate)
ORDER BY orderMonth;

-- 8 Find the top 5 customers by total payments.
SELECT customerNumber,round(max(amount)) AS total_pay
FROM payments 
GROUP BY customerNumber 
ORDER BY total_pay desc
LIMIT 5;

-- Part 4: Subqueries & Insights
-- 1 Find customers who made payments greater than the average payment.
SELECT customerNumber, amount
FROM payments
WHERE amount > (SELECT round(AVG(amount)) FROM payments);

-- 2 List products that have never been ordered.
SELECT  productcode,productLine
FROM products 
WHERE productcode NOT IN(SELECT productcode FROM orderdetails);

-- 3 Find the employee with the highest number of direct reports.
SELECT reportsTo AS managerNumber,count(*)AS num_direct_reports
FROM employees
WHERE reportsTo IS NOT NULL
GROUP BY reportsTo
ORDER BY num_direct_reports DESC
LIMIT 1;

-- 4 Show orders that contain the most expensive product. 
SELECT productCode,round(max(priceEach))AS expensive_product
FROM orderdetails
GROUP BY productCode
ORDER BY expensive_product DESC
LIMIT 1;

-- 5 List the top 3 offices with the highest total sales.
SELECT ofs.city, ofs.country,round(sum(ord.quantityOrdered * ord.priceEach), 2) AS total_sales
FROM orderdetails ord
JOIN orders o ON ord.orderNumber = o.orderNumber
JOIN customers c ON o.customerNumber = c.customerNumber
JOIN employees e ON c.salesRepEmployeeNumber = e.employeeNumber
JOIN offices ofs ON e.officeCode = ofs.officeCode
GROUP BY  ofs.city, ofs.country
ORDER BY total_sales DESC
LIMIT 3;

-- Part 5: Stored Procedures
-- 1 Create a procedure to get all orders by a given customer.
DELIMITER $$
CREATE PROCEDURE GetOrdersByCustomer(IN custNumber INT)
BEGIN
    SELECT o.orderNumber, o.orderDate, o.status
    FROM orders o
    WHERE o.customerNumber = custNumber;
END $$
DELIMITER ;
CALL GetOrdersByCustomer(103);

-- 2 Procedure: Find total sales between two dates
DELIMITER $$
CREATE PROCEDURE GetTotalSalesBetweenDates(IN startDate DATE, IN endDate DATE)
BEGIN
    SELECT SUM(od.quantityOrdered * od.priceEach) AS totalSales
    FROM orders o
    JOIN orderdetails od ON o.orderNumber = od.orderNumber
    WHERE o.orderDate BETWEEN startDate AND endDate;
END $$
DELIMITER ;
CALL GetTotalSalesBetweenDates('2004-01-01', '2004-12-31');

-- 3 Procedure: Show the best-selling product line
DELIMITER $$
CREATE PROCEDURE GetBestSellingProductLine()
BEGIN
    SELECT pl.productLine,
           SUM(od.quantityOrdered * od.priceEach) AS totalSales
    FROM orderdetails od
    JOIN products p ON od.productCode = p.productCode
    JOIN productlines pl ON p.productLine = pl.productLine
    GROUP BY pl.productLine
    ORDER BY totalSales DESC
    LIMIT 1;
END $$
DELIMITER ;

CALL GetBestSellingProductLine();

-- 4 Procedure: Display all customers handled by an employee
DELIMITER $$
CREATE PROCEDURE GetCustomersByEmployee(IN empNumber INT)
BEGIN
    SELECT c.customerNumber, c.customerName, c.country
    FROM customers c
    WHERE c.salesRepEmployeeNumber = empNumber;
END $$
DELIMITER ;


CALL GetCustomersByEmployee(1337);

--5 Procedure: Calculate yearly revenue given an input year
DELIMITER $$
CREATE PROCEDURE GetYearlyRevenue(IN inputYear INT)
BEGIN
    SELECT inputYear AS year,
           SUM(p.amount) AS totalRevenue
    FROM payments p
    WHERE YEAR(p.paymentDate) = inputYear;
END $$
DELIMITER ;


CALL GetYearlyRevenue(2004);

-- Part 6: Advanced Clauses
-- 1 Find customers who placed more than 5 orders.
SELECT c.customerNumber,c.customerName,COUNT(o.orderNumber) AS total_orders
FROM customers c
JOIN orders o
ON c.customerNumber = o.customerNumber
GROUP BY c.customerNumber, c.customerName
HAVING COUNT(o.orderNumber) > 5
ORDER BY total_orders DESC;

-- 2 List product lines where the average MSRP > 100.
SELECT pl.productline,round(AVG(p.MSRP))AS avg_msrp
FROM productlines pl 
JOIN products p
ON p.productLine=pl.productLine
GROUP BY pl.productLine
HAVING AVG (p.MSRP)>100
ORDER BY avg_msrp DESC;

-- 3 Show employees with more than 3 customers assigned.
SELECT e.employeeNumber,e.firstName,e.lastName,COUNT(c.customerNumber) AS total_customers
FROM employees e
JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
GROUP BY e.employeeNumber, e.firstName, e.lastName
HAVING COUNT(c.customerNumber) > 3
ORDER BY total_customers DESc;

-- 4 Display orders where the shippedDate is NULL.
SELECT orderNumber,shippedDate 
FROM orders 
WHERE shippedDate IS NULL;

-- 5 Categorize customers by credit limit: High, Medium, Low.
SELECT customerName ,creditLimit,
CASE
WHEN creditlimit >100000 THEN 'High'
WHEN creditlimit BETWEEN 50000 AND 100000 THEN 'Medium'
ELSE 'low'
END AS credit_limit
FROM customers 
ORDER BY creditlimit DESC;

-- 6 Find the top 10 most ordered products.
SELECT p.productName,od.productCode,sum(od.quantityOrdered)AS total_order
FROM products p
JOIN orderdetails od
ON p.productCode=od.productCode
GROUP BY p.productName,od.productCode
ORDER BY total_order DESC
LIMIT 10;

-- 7 Show the revenue of each product line.
SELECT productName,round(sum((quantityInStock*buyprice)))as total_revenue 
FROM products
GROUP BY productName
ORDER BY total_revenue DESC;

-- Part 7: Business Insights
-- 1 Which country generates the most revenue?
SELECT c.state,o.customernumber,od.orderNumber,round(sum(od.quantityOrdered*od.priceEach)) AS most_revenue
FROM orderdetails od
JOIN orders o
ON od.orderNumber=o.orderNumber
JOIN customers c 
ON c.customerNumber=o.customerNumber
GROUP BY o.customerNumber,od.orderNumber,c.customerNumber
ORDER BY most_revenue DESC ;

-- 2 Who are the top 5 sales representatives by payments?
SELECT e.employeeNumber,e.firstName,round(sum(p.amount))AS highest_payments
FROM customers c 
JOIN payments p
ON c.customerNumber=p.customerNumber
JOIN employees e
ON c.salesRepEmployeeNumber = e.employeeNumber
GROUP BY e.employeeNumber,e.firstName
ORDER BY highest_payments
LIMIT 5;

-- 3 Which month has the highest number of orders?
SELECT date_format(orderDate, '%Y-%m') AS order_month,count(orderNumber) AS total_orders
FROM orders
GROUP BY order_month
ORDER BY total_orders DESC
LIMIT 1;

-- 4 What is the average order size (quantity of products per order)?
SELECT round(AVG(order_qty)) AS avg_order_size
FROM (
   SELECT orderNumber, sum(quantityOrdered) AS order_qty
    FROM orderdetails
   GROUP BY orderNumber
)AS order_totals;

-- 5 Which product has the highest profit margin (MSRP - buyPrice)?
SELECT productName,(MSRP-buyPrice) AS margin
FROM products
ORDER BY margin DESC
LIMIT 1;

-- 6 Which office manages the largest number of customers?
SELECT o.city,count(c.customerNumber)AS total_customers
FROM customers c
JOIN employees e
ON c.salesRepEmployeeNumber=e.employeeNumber
JOIN offices o
ON e.officeCode=o.officeCode
GROUP BY o.city
ORDER BY total_customers DESC
LIMIT 1;

-- 7 Who are the most valuable customers (based on payments)?
SELECT c.customerName,round(sum(p.amount))AS total_amount 
FROM payments p
JOIN customers c
ON c.customerNumber=p.customerNumber
GROUP BY c.customerName
ORDER BY total_amount DESC;

-- 8 Find the trend of sales over years.
SELECT(o.orderDate)AS order_year,sum(round(od.quantityOrdered*priceEach)) AS total_sales 
FROM orderdetails od
JOIN orders o 
ON o.orderNumber=od.orderNumber
GROUP BY order_year;

-- 9 Which product line has highest stock but lowest sales?
 SELECT p.productLine,max(p.quantityInstock) highest_stock, min(od.quantityOrdered)AS low_sales 
FROM products p 
JOIN orderdetails od 
ON p.productCode=od.productCode
GROUP BY p.productLine
ORDER BY highest_stock DESC,low_sales ASC
LIMIT 1;

-- 10 Detect customers with zero payments.
SELECT customerNumber 
FROM customers 
WHERE customerNumber NOT IN(SELECT customerNumber FROM payments);

-- 11 Find the slowest-moving products (very few orders)
SELECT p.productName,od.productcode,sum(od.quantityordered)AS total_ordered
FROM orderdetails od
JOIN products p
ON p.productCode=od.productCode
GROUP BY p.productName,od.productCode
ORDER BY total_ordered ASC
LIMIT 5;






















