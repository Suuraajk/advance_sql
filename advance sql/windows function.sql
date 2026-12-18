use index_practice
show Tables
select * from customers

-- Yo query le country-wise total ta dincha, tara individual customer ko details chai hataidincha.
select Country, count(*) as total_customers from customers 
group by Country

-- Window Function ko advantage chai yehi ho:
-- Harek customer ko details pani dekhauna milcha ani tesko country ko total customers pani sangai dekhauna milcha.
select `first name`,Country, count(*) over(partition by Country) as total_customers 
from customers

-- partition query,PARTITION BY le data lai different groups ma divide garcha.

select `First Name`,`Last Name`, Country,
row_number() over(partition by Country
order by `Index`
) as row_num
from customers 

-- Hamro customer dataset ma sales amount chaina, tesaile ahile Index ko basis ma ranking gareko ho.

select `First Name`,
Country,
row_number() over (
order by `Index`
)as row_num,rank() over(
order by `Index`
) as customer_rank from customers

-- country wise ranking

select `First Name`, Country. rank() over(
partition by Country
order by `Index`
) as country_rank
from customers

-- DENSE_RANK() le same value lai same rank dincha tara bichma rank skip gardaina.
select `First Name`, Country,dense_rank() over(
order by `Subscription Date` DESC 
)as subscription_rank
from customers


-- LAG() = Agadi ko row ko value herne (previous row).
-- LEAD() = Pachhadi ko row ko value herne (next row).

select `First Name`,`Subscription Date`,
lag(`Subscription Date`) over (
order by `Subscription Date`
) as previous_date,
lead(`Subscription Date`) over(
order by `Subscription Date`
) as next_date
from customers

-- DENSE_RANK() le pani RANK() jastai ranking dincha. Tara difference chai, same value (tie) bhayepachi next rank skip gardaina.

select `First Name`, Country, `Subscription Date`,
dense_rank() over(order by `Subscription Date` desc)
as customer_rank from customers

-- country wise ranking
select `First Name`, Country, `Subscription Date`,
dense_rank() over(partition by Country
order by `Subscription Date` DESC
) as country_rank
from customers


-- NTILE() le data lai equal-sized groups ma divide garna help garcha.
select `First Name`,Country,`Subscription Date`,
NTILE(4) over(
order by `Subscription Date` DESC 
) as customer_group
from customers

-- Country anusar 4 groups banaune
select `First Name`,Country,`Subscription Date`,
ntile(4) over(
partition by Country
order by `Subscription Date` desc
) as country_group
from customers

-- SUM() OVER() le harek row dekhaudai total calculate garna sakcha.
select `First Name`, Country, `Index`,
sum(`Index`)over() as grand_total 
from customers

-- First row ko value bata total suru garcha.Arko row ko value add gardai jancha.Last row samma cumulative total calculate garcha.
select `First Name`, `Subscription Date`,`Index`,
sum(`Index`) over(
order by `Subscription Date`
)as running_total
from customers

-- AVG() OVER() le chai average calculate garera harek row sanga dekhauna sakcha.
select `First Name`, Country, `Index`,
avg(`Index`) over () as average_index
from customers

-- COUNT() OVER() le chai count calculate garera harek row sanga dekhauncha.
select `First Name`, Country,
count(*) over()as total_customers
from customers

-- Country-wise customer count
select `First Name`, Country,
count(*) over (
partition by Country
) as country_customers
from customers

-- FIRST_VALUE() le window bhitra ORDER BY anusar first ma aayeko row ko value return garcha.

select `First Name`, Country,`Subscription Date`,
first_value(`Subscription Date`) over(
order by `Subscription Date` asc
) as first_subscription
from customers


-- LAST_VALUE() le window bhitra ko last row ko value return garcha.
select `First Name`, Country,`Subscription Date`,
last_value(`Subscription Date`) over (
order by `Subscription Date` ASC 
ROWS between unbounded preceding and unbounded following
)as last_subs
from customers

-- - UNBOUNDED PRECEDING = window ko suruko row dekhi.
-- - UNBOUNDED FOLLOWING = window ko last row samma.
select `First Name`, Country,`Subscription Date`,
last_value(`Subscription Date`) over (
partition by Country
order by `Subscription Date` ASC 
ROWS between unbounded preceding and unbounded following
)as last_subs
from customers

-- PERCENT_RANK() le harek row ko position lai percentage ko form ma dekhauncha.

select `First Name`, Country, `Subscription Date`,
percent_rank() over(
-- partition by Country
order by `Subscription Date` asc
)as subscription_percent_rank
from customers

-- CUME_DIST() le current row ko value bhanda sano wa equal value bhayeka rows kati proportion ma chan bhanera calculate garcha.

select `First Name`,
`index`,
cume_dist() over(
order by `Index` asc
) as cumulative_distri
from customers 
limit 10





