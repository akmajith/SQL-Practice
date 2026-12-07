select * from sql_practice.fi_stg.dim_customer;

select * from sql_practice.fi_stg.dim_date;

select * from SQL_PRACTICE.FI_STG.DIM_PRODUCT;

with cte_data as
(
select date_trunc(month, order_date) as order_month,
sum(gross_sales) as monthly_sales
from SQL_PRACTICE.FI_STG.FACT_SALES
group by date_trunc(month, order_date)
)
select *, lead(monthly_sales) over (order by order_month) as next_month_sales
from cte_data
order by order_month;

select date_trunc(month, order_date) as order_month,
brand,
sum(case when promotion_type = 'No Promotion' then NET_SALES else 0 END) as NON_PROMOTIONAL_SALES,
sum(case when promotion_type != 'No Promotion' then NET_SALES else 0 END) as PROMOTIONAL_SALES
from fact_sales fs 
left join dim_product dp on fs.product_id = dp.product_id
group by order_month, brand
order by order_month;


select  * from dim_customer;


select product_id, row_number() over (partition by product_id order by product_id) from dim_product;

select product_id, count(*) from dim_product
group by product_id
having count(*) > 1;

with cte_data as
(
select product_id, row_number() over (partition by product_id order by updated_at desc) as rn
from dim_product
)
select * from cte_data where rn=1;

select coalesce(null,0);

select * from dim_customer dc;
select * from  fact_sales fs;

select * from dim_product;



create or replace table dim_test_product
as select * from dim_product;

select distinct dp.product_id, dp.product_name, sum(net_sales), count(distinct dp.product_id) 
from fact_sales fs inner join 
dim_test_product dp on fs.product_id = dp.product_id
group by dp.product_id, dp.product_name
order by dp.product_id asc;

select * from fact_sales
where product_id = '2001';

select * from dim_test_product
where product_id = '2001';

insert into dim_test_product
(product_id, product_name, brand, category, sub_category, list_price, product_status)
values (2001,'Cheerios Original 01','Cheerios','Cereal','Ready-to-eat Cereal','14.50','Active');

select * from dim_test_product
where product_id = '2001';


select  dp.product_id, dp.product_name, net_sales
from fact_sales fs inner join 
dim_test_product dp on fs.product_id = dp.product_id
where order_date = '2024-03-04'
--group by dp.product_id, dp.product_name
order by dp.product_id asc;

select * from fact_sales
where product_id = '2001'
and order_date = '2024-03-04';

select product_id, count(product_id) from dim_test_product
group by product_id
having count(product_id) > 1
;

delete from dim_test_product
where product_id in (
select product_id from
(
select *, row_number() over (partition by product_id order by product_id) as rn
from dim_test_product
order by product_id
) a
where rn > 1
);






select PRODUCT_ID from
(
SELECT
            PRODUCT_ID,
            ROW_NUMBER() OVER (
                PARTITION BY PRODUCT_ID
                ORDER BY PRODUCT_ID
            ) AS RN
        FROM DIM_TEST_PRODUCT
    )
    where rn =2 ;


select product_id, count(*) as record_count
from fact_sales
group by product_id
having record_count > 1;

select customer_id, count(*) from dim_customer
group by customer_id
having count(*) > 1;

select date_key, count(*) from dim_date
group by date_key
having count(*) > 1;

select count(*) from fact_sales fs
left join dim_product dp on fs.product_id = dp.product_id
where dp.product_id is null;

select count(*) from fact_sales fs
left join dim_customer dc on fs.customer_id= dc.customer_id
where dc.customer_id is null;


select count(*) from fact_sales fs
left join dim_date dd on fs.date_key= dd.date_key
where dd.date_key is null;


select * from fact_sales;


SELECT
    brand,
    SUM(NET_SALES) / COUNT(DISTINCT ORDER_ID) AS AOV
FROM SQL_PRACTICE.FI_STG.FACT_SALES fs 
left join dim_product dp on fs.product_id = dp.product_id
group by 1;


SELECT
    date_trunc(month, order_date) as order_month,
    brand,
    SUM(NET_SALES) 
FROM SQL_PRACTICE.FI_STG.FACT_SALES fs 
left join dim_product dp on fs.product_id = dp.product_id
group by 1, 2;



create schema if not exists sql_practice.fi_semantic;


