select * from order_item limit 10;

#Q1.How many order items are present in the dataset?
select count(*) as total_orders
from order_item;

#How many unique orders are represented in the order items table?
select 
count(distinct order_id) as unique_orders
from order_item;

#Total Unique Products
select 
count(distinct product_id) as total_unique_product
from order_item;

#Total Unique Sellers
select 
count(distinct seller_id) as unique_sellers
from order_item;

#Average Product Price
select
round(avg(price),2) as avg_price
from order_item;

#Minimum and Maximum Product Price
select
min(price) as min_price,
max(price) as max_price
from order_item;

#Total Sales Revenue
select
round(sum(price),2) as total_revenue
from order_item;

#Total Freight Charges
select 
round(sum(freight_value),2) as total_freight
from order_item;

#Average Freight Value
select
round(avg(freight_value),2) as avg_freight
from order_item;

#Order Items by Quantity per Order
select
order_id,
count(order_item_id) as total_item
from order_item
group by order_id
order by total_item desc
limit 10;

#Top 10 Best-Selling Products
select 
product_id,
count(*) as total_product_sold
from order_item
group by product_id
order by total_product_sold desc
limit 10;

#Top 10 Sellers by Order Items
select
seller_id,
count(*) as total_item
from order_item
group by seller_id
order by total_item desc
limit 10;

#Top 10 Sellers by Revenue
select
seller_id,
round(sum(price),2) total_revenue
from order_item
group by seller_id
order by total_revenue desc
limit 10;

#Average Selling Price by Seller
select 
seller_id,
round(avg(price),2) avg_seller_price
from order_item
group by seller_id
order by avg_seller_price desc
limit 10;

#Sellers with the Highest Freight Charges
select
seller_id,
round(sum(freight_value),2) as total_freight
from order_item
group by seller_id
order by total_freight desc 
limit 10;

#Products with the Highest Average Price
select
product_id,
round(avg(price),2) as avg_price
from order_item
group by product_id
order by avg_price desc
limit 10;

#Orders with the Highest Total Product Value
select 
order_id,
round(sum(price),2) as order_value
from order_item
group by order_id
order by order_value desc
limit 10;

#Orders with the Highest Number of Items
select 
order_id,
count(*) as total_items
from order_item
group by order_id
order by total_items desc;

#Sellers with More Than 100 Orders
select 
seller_id,
count(distinct order_id) as total_orders
from order_item
group by seller_id
having count(distinct order_id) > 100
order by total_orders desc 
limit 10;

#Sellers with Above-Average Revenue
with seller_revenue as(
	select
	seller_id,
	round(sum(price),2) as total_revenue
	from order_item
	group by seller_id)
select 
	seller_id,
	round(total_revenue,2) as total_revenue
	from seller_revenue
	where total_revenue > (select avg(total_revenue) from seller_revenue)
	order by total_revenue desc
    limit 10;
    
#Order Items by Price Category
select 
		case
        when price <100 then 'Low Price'
        when price between 100 and 500 then 'medium Price'
        else 'High Price'
        end as price_category,
count(*) as total_item
from order_item
group by price_category
order by total_item desc;

SELECT
    SUM(CASE WHEN price < 100 THEN 1 ELSE 0 END) AS low_price_items,

    SUM(CASE WHEN price BETWEEN 100 AND 500 THEN 1 ELSE 0 END) AS medium_price_items,

    SUM(CASE WHEN price > 500 THEN 1 ELSE 0 END) AS high_price_items

FROM order_item;


#Products with the Highest Total Freight Cost
select
product_id,
round(sum(freight_value),2) as total_freight
from order_item
group by product_id
order by total_freight desc
limit 10;

#Freight Cost as a Percentage of Product Price
select
round(avg((freight_value/price)*100),2) as avg_fright_pct
from order_item
where price > 0;

#Monthly Sales Revenue
select
date_format(o.order_purchase_timestamp, '%Y-%m') as order_month,
round(sum(oi.price),2) as monthly_revenue
from order_item oi
join orders o 
on oi.order_id = o.order_id
group by order_month
order by monthly_revenue;

#Revenue Contribution by Product
select 
product_id,
round(sum(price),2) as product_revenue,
round((sum(price)/(select sum(price) from order_item))*100,2) as revenue_pct
from order_item
group by product_id
order by product_revenue desc 
limit 10;