-- step 1 is totalling the revenue for each order
-- orders can have several items so sum them into one row per order
with order_revenue as (
	select order_id, 
		   sum(price) as item_revenue,
		   sum(price + freight_value) as revenue_with_freight
	from olist_order_items
	group by order_id
)
-- step 2 label each delivered order and add up revenue per label 
select 
case
	when cast(o.order_delivered_customer_date as date) <= cast(o.order_estimated_delivery_date as date)
	then 'On time'
	else 'Late'
	end as delivery_status,

	count(*) as orders,
	sum(rev.item_revenue) as item_revenue,
	sum(rev.revenue_with_freight) as revenue_with_freight,
	avg(rev.item_revenue) as avg_order_value, 
	-- each group's share of total revenue 
	-- sum(sum(...)) over () means "the grand total across all groups".
	100.0 * sum(rev.item_revenue) / sum(sum(rev.item_revenue)) over () as pct_of_total_revenue

from olist_orders as o
join order_revenue as rev
on o.order_id = rev.order_id
where o.order_status = 'delivered'
and o.order_delivered_customer_date is not null
group by 
	case 
		when cast(o.order_delivered_customer_date as date) <= cast(o.order_estimated_delivery_date as date)
		then 'On time'
		else 'Late'
end;