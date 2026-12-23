-- Question: How much more likely is a late order to get a one-star review?
-- Dataset: Olist (database: olist)
-- Created: 2026-12-11

-- Build temporary result per_order 
with per_order as (
	select o.order_id, 
		-- label each order as 'on time' or 'late' comparing dates
		-- use cast to strip time of day so that delivery still counts as on time
		case when cast(o.order_delivered_customer_date as date) 
		<= cast(o.order_estimated_delivery_date as date)
		then 'On time' else 'Late' end as delivery_status,
		-- flag orders with 1 if any of its reviews are equivalent 
		-- case turns each review into 1 or 0, and max picks highest values
		-- among orders so any order with two reviews counts as one.
		max(case when r.review_score = 1 then 1 else 0 end) as has_one_star
	-- join tables to only keep orders with at least one review 
	-- orders with no review get left out
	from olist_orders as o
	inner join olist_order_reviews as r
	on o.order_id = r.order_id
	-- only look at orders delivered with delivery date
	where o.order_status = 'delivered'
	and o.order_delivered_customer_date is not null
	-- group by collapses multiple review rows into one row per order
	group by o.order_id, 
		cast(o.order_delivered_customer_date as date), 
		cast(o.order_estimated_delivery_date as date)
) 
-- 2. Summarize the per_order results one row per delivery group 
select delivery_status, 
	-- how many orders are in each group
	count(*) as reviewed_orders, 
	-- orders with one star
	sum(has_one_star) as one_star_orders, 
	-- the share of orders in each group with one star
	1.0 * sum(has_one_star) /count(*) as one_star_rate,
	-- how many times the on time rate (on time shows 1, late shows the multiple)
	(1.0 * sum(has_one_star) / count(*))
		/ nullif(max(case when delivery_status = 'On time'
			then 1.0 * sum(has_one_star) / count(*) end) over (), 0) as times_on_time_rate
from per_order
group by delivery_status;