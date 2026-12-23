-- step 1 one row per delivered order tied to the real customer 
-- customer_unique_id with an on time / late label
with delivered as (
	select c.customer_unique_id, 
		o.order_id, 
		o.order_purchase_timestamp, 
		case 
		when cast(o.order_delivered_customer_date as date) <= cast(o.order_estimated_delivery_date as date)
		then 'On time'
		else 'Late'
		end as delivery_status
	from olist_orders as o
	join olist_customers as c
	on o.customer_id = c.customer_id
	where o.order_status = 'delivered'
	and o.order_delivered_customer_date is not null -- must have an arrival date
), 
-- step 2 for each customer number their orders in time order
-- 1 =  first order and count how many orders they have in total 
numbered as (
	select *, 
	row_number() over (partition by customer_unique_id
	order by order_purchase_timestamp) as order_number, 
	count(*) over (partition by customer_unique_id) as total_orders
	from delivered 
)
-- step 3 keep each customer's first order, group by whether it was late, 
-- and see how many customers ordered again
select delivery_status as first_order_experience, 
	count(*) as customers, 
	-- percent of customers who have more than one delivered order
	100.0 * sum(case when total_orders > 1 then 1 else 0 end) / count(*) as repeat_percent 
from numbered 
where order_number = 1
group by delivery_status;