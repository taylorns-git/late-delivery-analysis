-- Question: which states have the highest share of late deliveries? 
-- make temp table for one row per delivered order
with delivered_orders as (
	-- Get the ID of the order and the state the customer lives in, 
	-- and mark each order with 1 meaning late and 0 meaning on time. 
	select o.order_id, c.customer_state, 
		case 
		when cast(o.order_delivered_customer_date as date) > 
		cast(o.order_estimated_delivery_date as date) 
		then 1
		else 0
		end as is_late
	-- Pull information from the orders table and the customers table. 
	--  Match rows with customer ID and sort by the delivered orders only that have an arrival date. 
	from olist_orders as o
	join olist_customers as c
	on o.customer_id = c.customer_id
	where o.order_status = 'delivered'
	and o.order_delivered_customer_date is not null
)
-- Summarize into one row per state
select customer_state,
	count(*) as total_orders, 
	sum(is_late) as late_orders, 
	100.0 * sum(is_late) / count(*) as late_percent 
from delivered_orders
group by customer_state
having count(*) >= 100
order by late_percent desc;