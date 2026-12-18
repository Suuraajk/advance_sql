create database if not exists sales_3nf_practice;
use sales_3nf_practice
CREATE TABLE customers (
    customer_id      INT PRIMARY KEY,
    customer_name    VARCHAR(100),
    customer_email   VARCHAR(100),
    customer_phone   VARCHAR(50),
    customer_city    VARCHAR(50),
    customer_state   VARCHAR(50),
    customer_country VARCHAR(100)
);

CREATE TABLE employees (
    employee_id   INT PRIMARY KEY,
    employee_name VARCHAR(100),
    employee_dept VARCHAR(50)
);

CREATE TABLE suppliers (
    supplier_id      INT PRIMARY KEY,
    supplier_name    VARCHAR(100),
    supplier_country VARCHAR(100)
);

INSERT INTO suppliers
SELECT DISTINCT supplier_id, supplier_name, supplier_country
FROM learning_sql.sales_data;

INSERT INTO employees
SELECT DISTINCT employee_id, employee_name, employee_dept
FROM learning_sql.sales_data;

INSERT INTO customers
SELECT DISTINCT customer_id, customer_name, customer_email, customer_phone,
       customer_city, customer_state, customer_country
FROM learning_sql.sales_data;

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'suppliers', COUNT(*) FROM suppliers;

SELECT COUNT(*) FROM employees;
SELECT COUNT(*) FROM suppliers;
SELECT COUNT(*) FROM customers;

CREATE TABLE products (
    product_id       INT PRIMARY KEY,
    product_name     VARCHAR(100),
    product_category VARCHAR(50),
    unit_price       DECIMAL(10,2),
    supplier_id      INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE orders (
    order_id       INT PRIMARY KEY,
    order_date     DATE,
    customer_id    INT,
    employee_id    INT,
    payment_method VARCHAR(30),
    order_status   VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

CREATE TABLE order_items (
    row_id        INT PRIMARY KEY,
    order_id      INT,
    product_id    INT,
    quantity      INT,
    discount_pct  DECIMAL(5,2),
    total_amount  DECIMAL(10,2),
    shipping_date DATE NULL,
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
INSERT INTO products
SELECT DISTINCT product_id, product_name, product_category, unit_price, supplier_id
FROM learning_sql.sales_data;

INSERT INTO orders
SELECT DISTINCT order_id, order_date, customer_id, employee_id, payment_method, order_status
FROM learning_sql.sales_data;

INSERT INTO order_items
SELECT row_id, order_id, product_id, quantity, discount_pct, total_amount, shipping_date
FROM learning_sql.sales_data;

select * from products
select * from orders
select * from order_items
select  * from suppliers
select * from employees
select * from customers

-- JOINSSS 
-- Inner join- to find out product in each order line
select oi.row_id, oi.order_id, p.product_name, oi.quantity, oi.total_amount
from order_items oi
inner join products p on p.product_id = oi.product_id
order by oi.row_id
limit 10

-- inne join many tables----showing  everything about order 1002
select o.order_id,  o.order_date, c.customer_name, e.employee_name,
p.product_name, s.supplier_name, oi.quantity, oi.total_amount
from order_items oi
join orders o on o.order_id = oi.order_id
join customers c on c.customer_id = o.customer_id 
join employees e on e.employee_id = o.employee_id 
join products p on p.product_id = oi.product_id
join suppliers s on s.supplier_id = p.supplier_id 
where o.order_id = 1002

-- finding out how much did each category sell
select p.product_category, sum(oi.total_amount) as total_sales,
count(*) as lines_sold
from order_items oi
join products p on p.product_id = oi.product_id
group by p.product_category
order by total_sales desc

-- left join: har customer ko kati order chha (order nabhaeko customer pani dekhincha)
select c.customer_id, c.customer_name, count(o.order_id) as orders_placed
from customers c
left join orders o on o.customer_id = c.customer_id
group by c.customer_id, c.customer_name
order by orders_placed asc
limit 5;

-- left join + is null: order nagarne customer khojna
select c.customer_id, c.customer_name
from customers c
left join orders o on o.customer_id = c.customer_id
where o.order_id is null;

-- right join: customers table (right) ke sabai customer rakhcha
select c.customer_id, c.customer_name, o.order_id
from orders o
right join customers c on c.customer_id = o.customer_id
where o.order_id is null;

-- self join : aautai city ma baseko customers
select a.customer_name as customer_1,
b.customer_name as customer_2, a.customer_city
from customers a join customers b
on  a.customer_city = b.customer_city
and a.customer_id   < b.customer_id;
-- a.customer_id < b.customer_id	Important. Stops a customer pairing with themselves, and stops each pair appearing twice

-- CROSS JOIN,CROSS JOIN le first table ko each row lai second table ko every row sanga combine garcha.

select c.customer_name, e.employee_name
from customers c
cross join employees e

-- FULL OUTER JOIN,

SELECT
    c.customer_id,
    c.customer_name,
    o.order_id
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id

UNION

SELECT
    c.customer_id,
    c.customer_name,
    o.order_id
FROM customers c
RIGHT JOIN orders o
    ON c.customer_id = o.customer_id;
-- UNION le duplicate rows hataucha. Yo query le matched ra unmatched records dubai side bata include garcha.
