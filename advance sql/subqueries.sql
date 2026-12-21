use index_practice

select avg(`Index`) from customers

-- Inner SELECT (Subquery)
-- Index ko value average bhanda thulo bhayeka customers
select `First Name`,`Last Name`,Country,`Index`
from customers 
where `Index` > (
select avg (`Index`)
from customers
)
-- highest Index bhayeko customer find
select `First Name`, `Last Name`, Country,`Index`
from customers where `Index`=(
select max(`Index`)
from customers
)
-- Minimum Index
select `First Name`, `Last Name`, Country,`Index`
from customers where `Index`=(
select min(`Index`)
from customers
)
-- Single-row subquery bhaneko yesto subquery ho jasle exactly one row ko result return garcha.
-- Example: AVG(), MAX(), MIN(), COUNT() jasta aggregate functions le normally euta value return garchan.

-- Multiple-Row Subqueries, IN operator
select `First Name`, `Last Name`, Country
from customers where Country in(
select Country 
from customers
where Country in ('Nepal','India','Australia')
)

-- NOT IN operator
select `First Name`, `Last Name`, Country
from customers where Country not in(
select Country 
from customers
where Country not in ('Nepal','India','Australia')
)

-- ANY operator
select `First Name`, `Last Name`, `Index`
from customers where `Index` > any(
select `Index` 
from customers
where Country='Nepal')

-- ALL operator
select `First Name`, `Last Name`, `Index`
from customers where `Index` > all(
select `Index` 
from customers
where Country='Nepal')

-- EXISTS and NOT EXISTS
SELECT Country
FROM customers AS c1
WHERE EXISTS (
SELECT 1
FROM customers AS c2
WHERE c2.Country = c1.Country
);

SELECT Country
FROM customers AS c1
WHERE NOT EXISTS (
SELECT 1
FROM customers AS c2
WHERE c2.Country = c1.Country
);
-- Subquery inside JOIN


SELECT
    c.`First Name`,
    c.Country,
    t.total_customers
FROM customers c
JOIN (
    SELECT
        Country,
        COUNT(*) AS total_customers
    FROM customers
    GROUP BY Country
) AS t
ON c.Country = t.Country
LIMIT 10;
