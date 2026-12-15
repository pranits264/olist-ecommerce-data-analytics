select * from orders;

#Q1. What is the total number of orders in the orders table?
select 
count(*) as total_ordes 
from orders;

#Q2: Count orders by order status
select
order_status,
count(*) as total_orders
from orders 
group by order_status
order by total_orders desc;

#How many orders were placed each year?
select
year(order_purchase_timestamp) as order_year,
count(order_id) as total_orders
from orders 
group by order_year
order by order_year;


#Orders by year and month?
select
year(order_purchase_timestamp) as order_year,
monthname(order_purchase_timestamp) as order_month,
count(order_id) as total_orders
from orders
group by year(order_purchase_timestamp),
		month(order_purchase_timestamp),
		monthname(order_purchase_timestamp)
order by order_year, month(order_purchase_timestamp);

#Q5: What is the average number of days between order purchase and order approval?
select
round(avg(datediff(order_approved_at,order_purchase_timestamp)),2) as avg_days
from orders
where order_approved_at is not null;

#How many orders were approved on the same day they were purchased?
select
count(order_id) as same_day_approved_orders
from orders
where date(order_purchase_timestamp) = date(order_approved_at);

#How many orders were not approved?
select 
count(order_id) as total_orders
from orders
where order_approved_at is null;


#What is the average time taken to deliver orders after purchase?
select
round(avg(datediff(order_delivered_customer_date,order_purchase_timestamp)),2) as avg_delivery_days
from orders 
where order_delivered_customer_date is not null;


#What is the average estimated delivery time promised to customers?
select
round(avg(datediff(order_estimated_delivery_date,order_purchase_timestamp)),2) as avg_delivery_days
from orders
where order_estimated_delivery_date is not null;


#How many orders were delivered later than their estimated delivery date?
select
count(order_id) as total_orders
from orders
where order_delivered_customer_date > order_estimated_delivery_date;


#How many orders were delivered earlier than their estimated delivery date?
select
count(order_id) as total_orders
from orders
where order_delivered_customer_date < order_estimated_delivery_date;


#How many orders were delivered exactly on their estimated delivery date?
select
count(order_id) as total_orders
from orders
where order_delivered_customer_date = order_estimated_delivery_date;


#What is the average difference between estimated and actual delivery time for delivered orders?
select
round(avg(datediff(order_estimated_delivery_date,order_delivered_customer_date)),2) avg_delivery_days
from orders
where order_delivered_customer_date is not null;

#Which day of the week has the highest number of orders?
select 
dayname(order_purchase_timestamp),
count(order_id) as total_orders
from orders
group by dayofweek(order_purchase_timestamp) , dayname(order_purchase_timestamp)
order by total_orders ;

#Which hour of the day receives the highest number of orders?
select
hour(order_purchase_timestamp) as purchase_hour,
count(order_id) as total_orders
from orders 
group by purchase_hour
order by total_orders desc;

#What is the average time between order purchase and carrier handover?
select
round(avg(datediff(order_delivered_carrier_date,order_purchase_timestamp)),2) as avvg_carrier_days
from orders
where order_delivered_carrier_date is not null;


#What is the average time taken by the carrier to deliver orders to customers?
select
round(avg(datediff(order_estimated_delivery_date,order_delivered_carrier_date)),2) as avg_carrier_delivery_days
from orders
where order_estimated_delivery_date is not null
and order_delivered_carrier_date is not null;


#What percentage of orders were canceled or unavailable?
select
order_status,
count(*) as total_orders,
round(count(*) *100.0/(select count(*) from orders),2) as total_orders_pct
from orders
where order_status in ('canceled','unavailable')
group by order_status;


#How many orders have an actual delivery date but were not marked as delivered?
select 
count(*) as delivered_date_not_delivered_status
from orders
where order_delivered_customer_date is not null
and order_status <> 'delivered';


#What is the average number of items per order?
select
round(avg(item_count), 2) as avg_items_per_order
from
(
	select
	order_id,
	count(*) as item_count
	from order_item
	group by order_id
) as t;


#How many customers placed more than one order?
select
    COUNT(*) as repeat_customers
from (
    select
        c.customer_unique_id
    from customer c
    join orders o
        on c.customer_id = o.customer_id
    group by c.customer_unique_id
    having COUNT(o.order_id) > 1
) as repeat_customers;


#Q22 What percentage of total orders were placed by repeat customers?
with repeat_customer as (
	select
    customer_unique_id
    from customer
    group by customer_unique_id
    having count(*)>1)
select
round(count(o.order_id)*100.0 / (select count(*) from orders),2) as repeat_customer
from orders o 
join customer c
on o.customer_id = c.customer_id
join repeat_customer rc 
on c.customer_unique_id = rc.customer_unique_id;

#What is the average number of orders placed by repeat customers?
with repeat_customer as (
	select
    c.customer_unique_id,
    count(o.order_id) as total_orders
    from customer c 
    join orders o
    on c.customer_id = o.customer_id
    group by c.customer_unique_id
    having count(*) >1)

select
round(avg(total_orders),2) as avg_repeat_customer
from repeat_customer;

#What is the distribution of orders by purchase month and order status?
select
year(order_purchase_timestamp) as order_year,
monthname(order_purchase_timestamp) as order_month,
order_status,
count(order_id) as total_orders
from orders
group by 
	year(order_purchase_timestamp),
	month(order_purchase_timestamp),
    monthname(order_purchase_timestamp),
    order_status
order by 
	year(order_purchase_timestamp),
	month(order_purchase_timestamp),
    total_orders;


#How many orders were handed over to the carrier before they were officially approved?
select 
count(*) as invalid_carrier_handover_orders
from orders
where order_delivered_carrier_date is not null
and order_approved_at is not null
and order_delivered_carrier_date < order_approved_at;
























