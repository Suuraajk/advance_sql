use index_practice

select concat(`First Name`,' ',`Last Name`)as full_name
from customers

CREATE FUNCTION get_full_name(
    first_name VARCHAR(50),
    last_name VARCHAR(50)
)
RETURNS VARCHAR(101)
DETERMINISTIC
NO SQL
RETURN CONCAT(first_name, ' ', last_name);

SHOW FUNCTION STATUS
WHERE Db = 'index_practice'
AND Name = 'get_full_name';

SELECT get_full_name('John', 'Smith') AS full_name;

SELECT
    `First Name`,
    `Last Name`,
    get_full_name(`First Name`, `Last Name`) AS full_name
FROM customers
LIMIT 10;

-- IF / ELSE use garera condition check garinchha.
create function check_customer_type(
country_name varchar(100)
) returns varchar(20)
deterministic
no sql
BEGIN 
if country_name = 'Nepal' THEN return 'Domestic';
else
return 'International';
end if;
end;


select check_customer_type ('Nepal') as customer_type

select check_customer_type ('India') as customer_type

select `First Name`,`Last Name`, Country,
check_customer_type(Country) as customer_type
from customers limit 10

-- IF vs ELSEIF vs ELSE
-- mySQL ma multiple conditions check garna ELSEIF pani use garna milchha


-- Calculations inside Stored Functions,discount calculation function
create function calculate_discount(
original_price decimal(10,2),
discount_percentage decimal(5,2)
)
returns decimal(10,2)
deterministic
no sql
begin
	declare discount_amount decimal(10,2);
set discount_amount= original_price * discount_percentage / 100;
return original_price - discount_amount;
end;


select calculate_discount(1000,10) as final_price

-- same input = same output, so DETERMINISTIC navye not
-- NO SQL	SQL data access garne statement chaina
-- READS SQL DATA	Table bata data read garcha
-- MODIFIES SQL DATA	Database ko data modify garcha
-- CONTAINS SQL	SQL statements contain garcha, tara data read/write gardaina bhanne guarantee hudaina


CREATE FUNCTION get_location_customer_count(
country_name VARCHAR(100),
city_name VARCHAR(100)
)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
DECLARE total_customers INT;
SELECT COUNT(*)
INTO total_customers FROM customers
WHERE Country = country_name
AND City = city_name;
RETURN total_customers;
END;


SELECT get_location_customer_count('Germany', 'Berlin') AS total_customers;

SELECT get_location_customer_count('USA', 'New York') AS total_customers;

select Country, City, get_location_customer_count(Country,City) as total_customers 
from customers limit 10

show function status
-- Kunai specific function kasari create gareko thiyau bhanera complete definition herna
show create function get_full_name



