select * from customers -- done 
select * from category_translation -- done 
select * from olist_order_payments_dataset 
select * from order_items 
select * from products 
select * from orders

--find the higest revenue drivers 
select 
cu.customer_state, 
ca.product_category_name_english as product_category , oi.price , customer_id 
from products as pro 
left join  category_translation as ca 
on pro.product_category_name = ca.product_category_name
inner join order_items as oi
on pro.product_id = oi.product_id 
inner join orders as od 
on od.order_id = oi.order_id
inner join customers as cu
on od.customer_id = cu.customer_id  
where order_status = 'delivered'

-- building KPIs 

 -- finding the higest revenue drivers 

    SELECT
        cu.customer_state,
        ca.product_category_name_english AS product_category,
        oi.price,
        od.order_id 
    FROM products AS pro
    LEFT JOIN category_translation AS ca
        ON pro.product_category_name = ca.product_category_name
    INNER JOIN order_items AS oi
        ON pro.product_id = oi.product_id
    INNER JOIN orders AS od
        ON od.order_id = oi.order_id
    INNER JOIN customers AS cu
        ON od.customer_id = cu.customer_id
    WHERE od.order_status = 'delivered'







-- building KPIs 
WITH sales_data AS (
    SELECT
        cu.customer_state,
        ca.product_category_name_english AS product_category,
        oi.price,
        cu.customer_id ,
        od.order_id 
        
    FROM products AS pro
    LEFT JOIN category_translation AS ca
        ON pro.product_category_name = ca.product_category_name
    INNER JOIN order_items AS oi
        ON pro.product_id = oi.product_id
    INNER JOIN orders AS od
        ON od.order_id = oi.order_id
    INNER JOIN customers AS cu
        ON od.customer_id = cu.customer_id
    WHERE od.order_status = 'delivered'
)
select 
-- total revenue 
sum(price) as total_revenue ,
-- number or orders 
count(customer_id) as total_no_order,
-- avrage order value 
sum(price)/ count(distinct order_id) avrage_order_value ,
-- items per order 
 ROUND(COUNT(*)::numeric / COUNT(DISTINCT order_id), 2) AS items_per_order

from sales_data 



-- monthly revenue tables 
WITH sales_data AS (
    SELECT
        cu.customer_state,
        ca.product_category_name_english AS product_category,
        oi.price,
        cu.customer_id ,
        od.order_id ,
        order_purchase_timestamp

        
    FROM products AS pro
    LEFT JOIN category_translation AS ca
        ON pro.product_category_name = ca.product_category_name
    INNER JOIN order_items AS oi
        ON pro.product_id = oi.product_id
    INNER JOIN orders AS od
        ON od.order_id = oi.order_id
    INNER JOIN customers AS cu
        ON od.customer_id = cu.customer_id
    WHERE od.order_status = 'delivered'
),

monthly_summary as (
select 
DATE_TRUNC('month', order_purchase_timestamp)::date as month ,
sum(price) as monthly_revenue , 
count(distinct order_id) as total_orders 
from sales_data 
group by DATE_TRUNC('month', order_purchase_timestamp)::date 
)

select month, monthly_revenue ,total_orders ,
       round(
       (
       monthly_revenue - lag(monthly_revenue) over(order by month )
       ) * 100.0 
       / lag(monthly_revenue) over (order by month),
       2
       ) as MoM_growth
 from monthly_summary
order by month



--- revenue by category 
WITH sales_data AS (
    SELECT
        cu.customer_state,
        ca.product_category_name_english AS product_category,
        oi.price,
        cu.customer_id ,
        od.order_id 
        
    FROM products AS pro
    LEFT JOIN category_translation AS ca
        ON pro.product_category_name = ca.product_category_name
    INNER JOIN order_items AS oi
        ON pro.product_id = oi.product_id
    INNER JOIN orders AS od
        ON od.order_id = oi.order_id
    INNER JOIN customers AS cu
        ON od.customer_id = cu.customer_id
    WHERE od.order_status = 'delivered'
)
select 
product_category, 
sum(price) as revenue, 
round(
sum(price) * 100.0 / sum(sum(price)) over(), 2 
) as revenue_share,
count(order_id) as total_orders
from sales_data 
group by product_category 
order by revenue desc 









-- revenue by state 
WITH sales_data AS (
    SELECT
        cu.customer_state,
        ca.product_category_name_english AS product_category,
        oi.price,
        cu.customer_id ,
        od.order_id 
        
    FROM products AS pro
    LEFT JOIN category_translation AS ca
        ON pro.product_category_name = ca.product_category_name
    INNER JOIN order_items AS oi
        ON pro.product_id = oi.product_id
    INNER JOIN orders AS od
        ON od.order_id = oi.order_id
    INNER JOIN customers AS cu
        ON od.customer_id = cu.customer_id
    WHERE od.order_status = 'delivered'
)
select 
customer_state,
sum(price) as revenue ,
count(distinct customer_id) as total_customers,
round(sum(price) / count(distinct customer_id),2) as avg_order_value ,
    ROUND(
        SUM(price) * 100.0
        / SUM(SUM(price)) OVER (),
        2
    ) AS revenue_share_pct,
 
rank() over(
 order by sum(price) desc 
) as top_ranking 
from sales_data
group by customer_state 




