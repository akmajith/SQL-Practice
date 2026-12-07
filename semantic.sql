
CREATE OR ALTER SEMANTIC VIEW
SQL_PRACTICE.FI_SEMANTIC.SALES_SEMANTIC_VIEW

TABLES (
    sales AS SQL_PRACTICE.FI_STG.FACT_SALES
        PRIMARY KEY (SALES_LINE_ID),

    customers AS SQL_PRACTICE.FI_STG.DIM_CUSTOMER
        PRIMARY KEY (CUSTOMER_ID),

    products AS SQL_PRACTICE.FI_STG.DIM_PRODUCT
        PRIMARY KEY (PRODUCT_ID),

    dates AS SQL_PRACTICE.FI_STG.DIM_DATE
        PRIMARY KEY (DATE_KEY)
)

RELATIONSHIPS (
    sales_to_customer AS
        sales (CUSTOMER_ID) REFERENCES customers,

    sales_to_product AS
        sales (PRODUCT_ID) REFERENCES products,

    sales_to_date AS
        sales (DATE_KEY) REFERENCES dates
)

FACTS (
    sales.quantity AS QUANTITY,
    sales.unit_price AS UNIT_PRICE,
    sales.gross_sales AS GROSS_SALES,
    sales.discount_pct AS DISCOUNT_PCT,
    sales.net_sales AS NET_SALES
)

DIMENSIONS (
    -- Product dimensions
    products.brand AS BRAND
     COMMENT = 'Brand associated with the product',
    products.product_name AS PRODUCT_NAME
    COMMENT = 'Name of the product',
    products.category AS CATEGORY
    COMMENT = 'Main category of the product',
    products.sub_category AS SUB_CATEGORY
    COMMENT = 'Sub-category of the product',
    products.product_status AS PRODUCT_STATUS
    COMMENT = 'Status of the product',

    -- Customer dimensions
    customers.customer_name AS CUSTOMER_NAME,
    customers.customer_type AS CUSTOMER_TYPE,
    customers.channel AS CHANNEL
    COMMENT = 'Primary sales channel for the customer',
    customers.country AS COUNTRY,
    customers.region AS REGION,
    customers.customer_status AS CUSTOMER_STATUS,

    -- Date dimensions
    dates.full_date AS FULL_DATE,
    dates.day_of_month AS DAY,
    dates.month_number AS MONTH,
    dates.month_name AS MONTH_NAME,
    dates.quarter AS QUARTER,
    dates.year AS YEAR,
    dates.year_month AS YEAR_MONTH
    COMMENT = 'Month and year for filtering sales data',
    dates.day_of_week AS DAY_OF_WEEK,

    -- Sales dimensions
    sales.order_id AS ORDER_ID,
    sales.promotion_type AS PROMOTION_TYPE
)

METRICS (
    sales.total_net_sales AS SUM(NET_SALES)
     COMMENT = 'Total sales amount after discounts',

    sales.total_gross_sales AS SUM(GROSS_SALES)
    COMMENT = 'Total sales amount before discounts',

    sales.total_quantity_sold AS SUM(QUANTITY)
    COMMENT = 'Total quantity of units sold',

    sales.order_count AS COUNT(DISTINCT ORDER_ID)
    COMMENT = 'Total number of unique orders',

    sales.average_order_value AS
        SUM(NET_SALES) / NULLIF(COUNT(DISTINCT ORDER_ID), 0)
    COMMENT = 'Average net sales value per unique order'
)

COMMENT = 'Sales semantic view for business analytics';



select * from semantic_view(
SQL_PRACTICE.FI_SEMANTIC.SALES_SEMANTIC_VIEW
dimensions products.brand
metrics sales.total_net_sales
);

select * from semantic_view(
sql_practice.fi_semantic.sales_semantic_view
dimensions products.brand
metrics sales.total_net_sales
);

select p.brand, sum(fs.net_sales) as total_net_sales 
from sql_practice.fi_stg.fact_sales fs
left join sql_practice.fi_stg.dim_product p on fs.product_id = p.product_id
group by p.brand
order by p.brand;


select p.channel, d.year_month,sum(fs.net_sales) as total_net_sales  , sum(fs.net_sales) /count(distinct fs.order_id) as average_order_value
from sql_practice.fi_stg.fact_sales fs
left join sql_practice.fi_stg.dim_customer p on fs.customer_id = p.customer_id
left join sql_practice.fi_stg.dim_date d on fs.date_key = d.date_key
group by  1,2
order by  1,2;

select * from semantic_view(
sql_practice.fi_semantic.sales_semantic_view
dimensions customers.channel,
     dates.year_month
metrics sales.total_net_sales,
     sales.average_order_value
);



SELECT *
FROM SEMANTIC_VIEW(
    SQL_PRACTICE.FI_SEMANTIC.SALES_SEMANTIC_VIEW
    DIMENSIONS
        customers.channel,
        dates.year_month
    METRICS
        sales.total_net_sales,
        sales.average_order_value
)
ORDER BY channel, year_month;

select distinct date_trunc('year', order_date) as year_date, date_trunc('month', order_date) as order_month
from sql_practice.fi_stg.fact_sales
order by year_date, order_month;

select  distinct date_trunc('year', order_date) as year_date, date_trunc('month', order_date) as order_month,
sum(net_sales), 
(case when date_trunc('month', order_date) >= '2026-01-01' then SUM(NET_SALES)*2 else sum(net_sales) end) as updated_net_sales
from sql_practice.fi_stg.fact_sales
group by all
order by year_date, order_month;

select * from sql_practice.fi_stg.dim_product;



CREATE OR REPLACE SEMANTIC VIEW
SQL_PRACTICE.FI_STG.VW_SALES_ANALYTICS 
SELECT
    fs.SALES_LINE_ID,
    fs.ORDER_ID,
    fs.ORDER_DATE,
    fs.QUANTITY,
    fs.GROSS_SALES,
    fs.NET_SALES,
    dc.CUSTOMER_NAME,
    dc.CHANNEL,
    dc.REGION,
    dp.PRODUCT_NAME,
    dp.BRAND,
    dp.CATEGORY,
    dd.YEAR,
    dd.YEAR_MONTH

FROM SQL_PRACTICE.FI_STG.FACT_SALES fs

LEFT JOIN SQL_PRACTICE.FI_STG.DIM_CUSTOMER dc
    ON fs.CUSTOMER_ID = dc.CUSTOMER_ID

LEFT JOIN SQL_PRACTICE.FI_STG.DIM_PRODUCT dp
    ON fs.PRODUCT_ID = dp.PRODUCT_ID

LEFT JOIN SQL_PRACTICE.FI_STG.DIM_DATE dd
    ON fs.DATE_KEY = dd.DATE_KEY;



