
use index_practice

CREATE TABLE customers_big (
  `Index`             INT,
  `Customer Id`       VARCHAR(50),
  `First Name`        VARCHAR(100),
  `Last Name`         VARCHAR(100),
  `Company`           VARCHAR(255),
  `City`              VARCHAR(100),
  `Country`           VARCHAR(100),
  `Phone 1`           VARCHAR(100),
  `Phone 2`           VARCHAR(100),
  `Email`             VARCHAR(255),
  `Subscription Date` VARCHAR(20),
  `Website`           VARCHAR(255)
);
select count(*) from customers_big
select `First Name`,`Last Name`,`company` FROM customers_big where City ='Ambershire'
select * from customers_big
select count(*) from customers_big

show index from customers_big

-- indexing practice on customers_big (2 million rows)
use index_practice;

-- data check
select count(*) from customers_big;
describe customers_big;
show index from customers_big;

-- kati different value chha herne (selectivity)
select count(*) as total_rows,
       count(distinct `Email`) as distinct_emails,
       count(distinct `City`) as distinct_cities,
       count(distinct `Country`) as distinct_countries
from customers_big;

analyze table customers_big;
show index from customers_big;   -

-- q1 email
explain analyze select * from customers_big where `Email` = 'jhouse@duarte.com';
-- before:-> -> Filter: (customers_big.Email = 'jhouse@duarte.com')  (cost=218094 rows=192112) (actual time=0.0534..2495 rows=1 loops=1)
--     -> Table scan on customers_big  (cost=218094 rows=1.92e+6) (actual time=0.0408..2305 rows=2e+6 loops=1)

-- q2 country
explain analyze select * from customers_big where `Country` = 'Norway';
-- before:-> -> Filter: (customers_big.Country = 'Norway')  (cost=218094 rows=192112) (actual time=0.863..2489 rows=8187 loops=1)
--     -> Table scan on customers_big  (cost=218094 rows=1.92e+6) (actual time=0.0983..2299 rows=2e+6 loops=1)

-- q3 country ra city
explain analyze select * from customers_big
where `Country` = 'Ireland' and `City` = 'Lake Sheliatown';
-- before:-> -> Filter: ((customers_big.City = 'Lake Sheliatown') and (customers_big.Country = 'Ireland'))  (cost=218094 rows=19211) (actual time=0.0443..2622 rows=1 loops=1)
--     -> Table scan on customers_big  (cost=218094 rows=1.92e+6) (actual time=0.0402..2344 rows=2e+6 loops=1)

-- q4 city matra
explain analyze select * from customers_big where `City` = 'Lake Sheliatown';
-- before:-> Filter: (customers_big.City = 'Lake Sheliatown')  (cost=218094 rows=192112) (actual time=0.0396..2504 rows=12 loops=1)
--     -> Table scan on customers_big  (cost=218094 rows=1.92e+6) (actual time=0.0364..2302 rows=2e+6 loops=1)

-- q5 email ends with
explain analyze select * from customers_big where `Email` like '%.com';
-- before:-> Filter: (customers_big.Email like '%.com')  (cost=218094 rows=213436) (actual time=0.0414..3140 rows=1.2e+6 loops=1)
--     -> Table scan on customers_big  (cost=218094 rows=1.92e+6) (actual time=0.0327..2398 rows=2e+6 loops=1)

-- q6 upper function
explain analyze select * from customers_big where upper(`Email`) = 'JHOUSE@DUARTE.COM';
-- before:-> Filter: (upper(customers_big.Email) = 'JHOUSE@DUARTE.COM')  (cost=218094 rows=1.92e+6) (actual time=0.0565..2893 rows=1 loops=1)
--     -> Table scan on customers_big  (cost=218094 rows=1.92e+6) (actual time=0.0396..2392 rows=2e+6 loops=1)

-- q7 newest 10
explain analyze select * from customers_big order by `Subscription Date` desc limit 10;
-- before:-> Limit: 10 row(s)  (cost=218094 rows=10) (actual time=3348..3348 rows=10 loops=1)
--     -> Sort: customers_big.`Subscription Date` DESC, limit input to 10 row(s) per chunk  (cost=218094 rows=1.92e+6) (actual time=3348..3348 rows=10 loops=1)
--         -> Table scan on customers_big  (cost=218094 rows=1.92e+6) (actual time=0.0334..2464 rows=2e+6 loops=1)

-- q8 email starts with
explain analyze select * from customers_big where `Email` like 'jhouse%';
-- before:-> Filter: (customers_big.Email like 'jhouse%')  (cost=218094 rows=213436) (actual time=0.087..2660 rows=21 loops=1)
--     -> Table scan on customers_big  (cost=218094 rows=1.92e+6) (actual time=0.0514..2352 rows=2e+6 loops=1)



-- index banaune 

create index customers_email on customers_big(`Email`);
-- build time:17s

create index customers_country on customers_big(`Country`);
-- build time:14s

create index customers_sub_date on customers_big(`Subscription Date`);
-- build time:13s

analyze table customers_big;
show index from customers_big;

-- same query feri run(after)

-- q1
explain analyze select * from customers_big where `Email` = 'jhouse@duarte.com';
-- after:-> Index lookup on customers_big using customers_email (Email='jhouse@duarte.com')  (cost=1.1 rows=1) (actual time=0.0424..0.0473 rows=1 loops=1)


-- q2
explain analyze select * from customers_big where `Country` = 'Norway';
-- after:-> Index lookup on customers_big using customers_country (Country='Norway')  (cost=16207 rows=14734) (actual time=0.111..115 rows=8187 loops=1)


-- q3
explain analyze select * from customers_big
where `Country` = 'Ireland' and `City` = 'Lake Sheliatown';
-- after:-> Filter: (customers_big.City = 'Lake Sheliatown')  (cost=14673 rows=1453) (actual time=0.0346..109 rows=1 loops=1)
--     -> Index lookup on customers_big using customers_country (Country='Ireland')  (cost=14673 rows=14528) (actual time=0.033..106 rows=8073 loops=1)


-- q4 (city ma index chhaina)
explain analyze select * from customers_big where `City` = 'Lake Sheliatown';
-- after:-> Filter: (customers_big.City = 'Lake Sheliatown')  (cost=218482 rows=192501) (actual time=0.0421..2478 rows=12 loops=1)
--     -> Table scan on customers_big  (cost=218482 rows=1.93e+6) (actual time=0.0385..2279 rows=2e+6 loops=1)


-- q7
explain analyze select * from customers_big order by `Subscription Date` desc limit 10;
-- after:-> Limit: 10 row(s)  (cost=0.135 rows=10) (actual time=0.0599..0.109 rows=10 loops=1)
--     -> Index scan on customers_big using customers_sub_date (reverse)  (cost=0.135 rows=10) (actual time=0.059..0.108 rows=10 loops=1)


-- q8
explain analyze select * from customers_big where `Email` like 'jhouse%';
-- after:-> Index range scan on customers_big using customers_email over ('jhouse' <= Email <= 'jhouse􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿􏿿'), with index condition: (customers_big.Email like 'jhouse%')  (cost=26.2 rows=21) (actual time=0.0773..0.422 rows=21 loops=1)



-- ===== composite index (country, city) =====

create index customers_country_city on customers_big(`Country`, `City`);
analyze table customers_big;

-- q3 feri
explain analyze select * from customers_big
where `Country` = 'Ireland' and `City` = 'Lake Sheliatown';
-- after composite:-> Index lookup on customers_big using customers_country_city (Country='Ireland', City='Lake Sheliatown')  (cost=1.1 rows=1) (actual time=0.0286..0.0322 rows=1 loops=1)


-- country matra (first column)
explain analyze select * from customers_big where `Country` = 'Ireland';
-- after composite:-> Index lookup on customers_big using customers_country (Country='Ireland')  (cost=15981 rows=14528) (actual time=0.0306..95.4 rows=8073 loops=1)


-- city matra (second column)
explain analyze select * from customers_big where `City` = 'Lake Sheliatown';
-- after composite:-> Filter: (customers_big.City = 'Lake Sheliatown')  (cost=218353 rows=192371) (actual time=0.0366..2459 rows=12 loops=1)
--     -> Table scan on customers_big  (cost=218353 rows=1.92e+6) (actual time=0.0338..2260 rows=2e+6 loops=1)




--index use nahune case 

-- q5 feri (ends with)
explain analyze select * from customers_big where `Email` like '%.com';
-- after:

-- q6 feri (function)
explain analyze select * from customers_big where upper(`Email`) = 'JHOUSE@DUARTE.COM';
-- after:

-- q6 fix, function hataune
explain analyze select * from customers_big where `Email` = 'JHOUSE@DUARTE.COM';
-- fixed:


--  index ko cost 

-- disk space
select round(data_length / 1024 / 1024) as data_mb,
       round(index_length / 1024 / 1024) as index_mb
from information_schema.tables
where table_schema = 'index_practice'
  and table_name = 'customers_big';
-- data_length / 1024 / 1024 le bytes lai megabytes banaucha
-- data_mb:     index_mb:

show index from customers_big;



