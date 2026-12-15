use olist;
show tables;

#Q1. Calculate the total number of unique customers in the Olist database.
select count(distinct customer_unique_id) as unique_cusomers
from customer;

#Q2. Identify the total number of customers in each state.
select 
customer_state,
count(distinct customer_unique_id) as total_customer
from customer
group by customer_state
order by total_customer desc;

#Q3.Identify the top 10 cities with the highest number of unique customers.
select 
customer_city,
count(distinct customer_unique_id) as total_customer
from customer
group by customer_city
order by total_customer desc
limit 10;

#Q4. Calculate the percentage distribution of customers across different states.
select
customer_state,
count(distinct customer_unique_id) as total_customer,
round(count(distinct customer_unique_id)*100/
(select count(distinct customer_unique_id) from customer),2) as customer_percentage
from customer
group by customer_state
order by customer_percentage desc;

#Q6. Which cities have the highest number of repeat customers?
select 
c.customer_city,
count(distinct customer_unique_id) as repeat_customers
from customer c
join orders o 
	on c.customer_id = o.customer_id
group by c.customer_city
having count(distinct o.order_id) > 1;

#Q7. How many repeat customers are there?
select 
count(*) as repeat_customers
from
(select 
c.customer_city,
count(distinct customer_unique_id) as repeat_customers
from customer c
join orders o 
	on c.customer_id = o.customer_id
group by c.customer_city
having count(distinct o.order_id) > 1)
as repeat_customers;

#Q8. What percentage of customers are repeat customers?
select
round(count(*)*100/
(select count(distinct customer_unique_id) from customer),2) as repeat_customer_percentage
from
(select 
c.customer_city,
count(distinct customer_unique_id) as repeat_customers
from customer c
join orders o 
	on c.customer_id = o.customer_id
group by c.customer_city
having count(distinct o.order_id) > 1)
as repeat_customers;

#Q9. Which customers have placed the highest number of orders?
select
c.customer_unique_id,
count(distinct o.order_id) as total_order
from customer c
join orders o
on c.customer_id = o.customer_id
group by c.customer_unique_id
order by total_order desc
limit 10;

#Q10. Which customer states have the most repeat customers?
select
customer_state,
count(*) as repeat_customer
from
(select 
c.customer_state,
c.customer_unique_id
from customer c 
join orders o
on c.customer_id = o.customer_id
group by c.customer_state,c.customer_unique_id
having count(distinct o.order_id) > 1) as repeat_customer
group by customer_state
order by repeat_customer desc;

#Q11. How many new customers did Olist acquire each year?
with customer_first_order as(
select 
c.customer_unique_id,
min(o.order_purchase_timestamp) as first_order_date
from customer c 
join orders o 
on c.customer_id = o.customer_id
group by c.customer_unique_id)
select 
year(first_order_date) as acqutition_year,
count(*) as new_customer
from customer_first_order
group by acqutition_year
order by new_customer;

#Q12. How many new customers did Olist acquire each month?
with customer_first_order as(
select 
c.customer_unique_id,
min(o.order_purchase_timestamp) as first_order_date
from customer c 
join orders o 
on c.customer_id = o.customer_id
group by c.customer_unique_id)
select 
date_format(first_order_date, '%Y-%m') as acqutition_month,
count(*) as new_customer
from customer_first_order
group by date_format(first_order_date, '%Y-%m')
order by new_customer;

#Q13. What was the year-over-year customer acquisition growth?
with customer_first_order as(
	select 
	c.customer_unique_id,
	min(o.order_purchase_timestamp) as first_order_date
	from customer c 
	join orders o 
	on c.customer_id = o.customer_id
	group by c.customer_unique_id),
yearly_customers as (
	select
    year(first_order_date) as year,
    count(*) as new_customer
    from customer_first_order
    group by year(first_order_date))
select 
	year,
	new_customer,
	lag(new_customer) over(order by year) as previous_year,
	round((new_customer-lag(new_customer) over(order by year))*100/
	lag(new_customer) over(order by year),2) as growth_percentage
	from yearly_customers
	order by year;

#Q14. How many customers placed 1, 2, 3, 4 or more orders?
select
total_orders,
count(*) as number_of_customer
from
(select
	c.customer_unique_id,
	count(o.order_id) as total_orders
	from customer c 
	join orders o 
	on c.customer_id = o.customer_id
	group by c.customer_unique_id) as customer_orders 
group by total_orders
order by total_orders;

#Q15. Who are the top 10 customers by total spending?
select
c.customer_unique_id,
round(sum(p.payment_value),2) as total_spending
from customer c 
join orders o
on c.customer_id = o.customer_id
join payment p
on o.order_id = p.order_id
group by c.customer_unique_id
order by total_spending desc limit 10;

#Q16. Which states generate the highest total revenue?
select
c.customer_state,
round(sum(p.payment_value),2) as total_revenue
from customer c 
join orders o
on c.customer_id = o.customer_id
join payment p
on o.order_id = p.order_id
group by c.customer_state
order by total_revenue desc limit 10;

#Q17. What is the average spending per customer in each state?
select
	customer_state,
	round(avg(customer_spending),2) as avg_spending
from(
	select
	c.customer_state,
	c.customer_unique_id,
	sum(p.payment_value) as customer_spending
	from customer c 
	join orders o
	on c.customer_id = o.customer_id
	join payment p
	on o.order_id = p.order_id
	group by c.customer_state,c.customer_unique_id) as t
group by customer_state
order by avg_spending;

#Q18. Which payment methods are most popular among customers?
select 
payment_type,
count(*) as total_payment,
round(sum(payment_value),2) as total_payment_value
from payment
group by payment_type
order by total_payment desc;

#Q19. What is the average review score given by customers in each state?
select 
c.customer_state,
round(avg(r.review_score),2) as avg_review_score
from customer c 
join orders o
on c.customer_id = o.customer_id
join review r 
on o.order_id = r.order_id
group by c.customer_state
order by avg_review_score desc;

#Q20. Which states have the highest percentage of low customer ratings?
select
c.customer_state,
count(*) as total_review,
sum(case when r.review_score <=2 then 1 else 0 end) as low_review,
round(sum(case when r.review_score <=2 then 1 else 0 end)*100.0/count(*),2) as low_rating_percentage
from customer c 
join orders o
on c.customer_id = o.customer_id
join review r 
on o.order_id = r.order_id
group by c.customer_state
order by low_rating_percentage desc;

#Q21. Which states have the highest late delivery rate?
select 
	c.customer_state,
	count(*) as total_orders,
	sum(case when o.order_delivered_customer_date > o.order_estimated_delivery_date then 1 else 0 end) as late_orders,
	round(sum(case when o.order_delivered_customer_date > o.order_estimated_delivery_date then 1 else 0 end)*100.0
	/count(*),2) as lat_delivery_percentage
from customer c 
join orders o
	on c.customer_id = o.customer_id
group by c.customer_state
order by lat_delivery_percentage desc;

#Q22. Which states have the highest order cancellation rate?
select 
c.customer_state,
count(*) as total_orders,
sum(case when o.order_status='canceled' then 1 else 0 end) as cancelled_orders,
round(sum(case when o.order_status='canceled' then 1 else 0 end)*100.0/
count(*),2) as cancelled_percentage
from customer c 
join orders o 
	on c.customer_id = o.customer_id
group by c.customer_state
order by cancelled_percentage desc;

#Q23. What is the average number of orders placed by each customer in different states?
select
    customer_state,
    round(avg(total_orders), 2) as avg_order
from (
    select
        c.customer_state,
        c.customer_unique_id,
        COUNT(o.order_id) as total_orders
    from customer c
    join orders o
        on c.customer_id = o.customer_id
    group by c.customer_state, c.customer_unique_id
) as t
group by customer_state
order by avg_order desc;

#Q24. How many customers purchased in multiple years?
select
count(*) as customer_multi_year
from
	(select
	c.customer_unique_id
	from customer c 
	join orders o
		on c.customer_id = o.customer_id
	group by c.customer_unique_id 
	having count(distinct year(o.order_purchase_timestamp))>1 ) 
    as repeat_yearly_customer;


#Q25. Which customer cities generate the highest revenue?
select
c.customer_city,
round(sum(p.payment_value),2) as total_revenue
from customer c 
join orders o
on c.customer_id = o.customer_id
join payment p 
on o.order_id = p.order_id
group by c.customer_city
order by total_revenue desc
limit 10 ;