#Q1. What is the total number of payment records in the payments table
select count(*) as total_payment_records
from payment;

#Q2. What is the total payment amount by payment type?
select 
payment_type,
round(sum(payment_value),2) as total_payment
from payment
group by payment_type
order by total_payment desc;

#Q3. What is the number of transactions for each payment type?
select 
payment_type,
count(*) as total_payment_transaction
from payment
group by payment_type
order by  total_payment_transaction desc;

#Q4. What is the average payment value for each payment type?
select 
payment_type,
round(avg(payment_value),2) as avg_payment
from payment
group by payment_type
order by avg_payment desc;

#Q5. What is the maximum payment value for each payment type
select 
payment_type,
round(max(payment_value),2) as max_payment
from payment
group by payment_type
order by max_payment desc;

#Q6. What is the minimum payment value for each payment type?
select 
payment_type,
round(min(payment_value),2) as min_payment
from payment
group by payment_type
order by min_payment desc;

#Q7. What is the total payment amount by installment count?
select 
payment_installments,
count(*) as total_transaction,
round(sum(payment_value),2) as total_payment
from payment
group by payment_installments
order by payment_installments;

#Q8. What is the average payment value by installment count?
select
payment_installments,
count(*) as total_transaction,
round(avg(payment_value),2) as avg_total_payment
from payment
group by payment_installments
order by payment_installments;

#Q9. How many unique orders use each payment type?
select 
payment_type,
count(distinct order_id) as unique_orders
from payment
group by payment_type
order by unique_orders desc;

#Q10. How many orders use more than one payment method?
select
count(*) as orders_with_multiple_payment_methods
from
	(select 
	order_id
	from payment
	group by order_id
	having count(*) > 1)
as multiple_payment;

#Q12. What percentage of orders have multiple payment records?
select
round(count(case when payment_count >1 then 1 end)*100.0/count(*),2)
as orders_with_multiple_payment_methods
from
	(select 
	order_id,
    count(*) as payment_count
	from payment
	group by order_id)
as payment_summary;

#Q13. What is the total payment value per order on average?
select
round(avg(order_payment),2) as average_payment_per_order
from 
	(select
	order_id,
	sum(payment_value) as order_payment
	from payment
	group by order_id
	) as order_summary;
    
#Q14. Which payment installment count generates the highest total payment value?
select
payment_installments,
round(sum(payment_value),2) as total_payment
from payment
group by payment_installments
order by total_payment desc
limit 1;


#Q15. What percentage of total payment value comes from each payment type?
with total_payment as (
	select
    sum(payment_value) as grand_total
    from payment
)
select 
p.payment_type,
round(sum(p.payment_value),2) as total_payment,
round(sum(p.payment_value)*100.0/t.grand_total,2) as payment_pct
from payment p
cross join total_payment t
group by p.payment_type,t.grand_total
order by payment_pct desc;

select 
payment_type,
round(sum(payment_value),2) as total_payment,
round(sum(payment_value)*100/( select sum(payment_value) from payment),2) as payment_pct
from payment
group by payment_type
order by payment_pct desc;


#Q16. Which orders have the highest total payment value?
select
order_id,
round(sum(payment_value),2) as total_payment
from payment
group by order_id
order by total_payment desc limit 10;


#Q17. What is the monthly total payment value?
select
date_format(o.order_purchase_timestamp, '%Y-%m') as order_month,
round(sum(payment_value),2) as total_payment
from payment p
join orders o 
on p.order_id = o.order_id
group by order_month
order by order_month;


#Q18. What is the total payment value by order status?
select
o.order_status,
count(distinct p.order_id) as total_orders,
round(sum(payment_value),2) as total_payment
from payment p
join orders o 
on p.order_id = o.order_id
group by o.order_status
order by total_payment desc;

#Q19. What is the average payment value by order status?
select
o.order_status,
count(distinct p.order_id) as total_orders,
round(sum(p.payment_value)/count(distinct p.order_id),2) as avg_payment_value
from payment p
join orders o 
on p.order_id = o.order_id
group by o.order_status
order by avg_payment_value desc; 

#Q20. What percentage of total payment value comes from delivered orders?
with payment_status as (
	select 
	o.order_status,
	sum(p.payment_value) as total_payment
	from payment p 
	join orders o
	on p.order_id = o.order_id
	group by o.order_status)
select
order_status,
round(total_payment,2) as total_payment,
round(total_payment*100.0/sum(total_payment) over(),2) as payment_pct
from payment_status
order by payment_pct desc;

#Q21. What is the highest payment value recorded for each order?
select
order_id,
max(payment_value) as highest_payment
from payment
group by order_id
order by highest_payment desc limit 10;

#Q22. Which payment installment count has the highest average payment value?
select
payment_installments,
count(*) as total_transaction,
round(avg(payment_value),2) as avg_payment
from payment
group  by payment_installments
order by avg_payment desc limit 5;

#Q23. What is the total payment value by payment type and installment count?
select 
payment_type,
payment_installments,
count(*) as total_transaction,
round(sum(payment_value),2) as payment_value
from payment
group by payment_type, payment_installments
order by payment_type, payment_installments;

#Q24. What is the average total order value by payment type?
with order_payment as (
	select 
	order_id,
	payment_type,
	sum(payment_value) as total_payment
	from payment 
	group by order_id, payment_type)
select
payment_type,
count(*) as total_ordes,
round(avg(total_payment),2) as avg_payment
from order_payment
group by payment_type
order by avg_payment desc;

#Q25. How much payment value comes from first and additional payment records?
select 
	case
    when payment_sequential = 1 then 'First payment'
    else 'additional_payent' end as payment_sequential_type,
count(*) as total_records,
count(distinct order_id) as total_orders,
round(sum(payment_value),2) as total_payment
from payment
group by payment_sequential_type
order by total_payment desc;




















