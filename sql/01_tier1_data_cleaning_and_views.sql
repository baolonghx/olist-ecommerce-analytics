use Olist
go
select count(*) as total_rows, 
	count(distinct o.order_id) as distinct_orders, 
	min(o.order_purchase_timestamp) as min_purchase_date,
	max(o.order_purchase_timestamp) as max_purchase_date,
	sum(case when o.order_status = 'delivered' and o.order_delivered_customer_date is null then 1 else 0 end) as delivered_missing_date
	from orders as o;
go
select count(*) as total_rows_oi,
		count(distinct oi.order_id) as distinct_orders_oi,
		sum(case when oi.freight_value is null then 1 else 0 end) as null_freight_value,
		sum(case when oi.price is null or oi.order_item_id is null or oi.product_id is null or oi.order_id is null then 1 else 0 end) as null_column
	from order_items as oi
go
--VIEW FACT TABLE
create or alter view vw_fact_orders as
with order_item_agg as (
	select oi.order_id,
		count(oi.order_item_id) as total_items,
		round(sum(oi.price), 2) as total_product_revenue,
		round(sum(oi.freight_value),2) as total_freight_value
		from order_items as oi
	group by oi.order_id
), order_payment_agg as (
	select op.order_id,
		round(sum(op.payment_value) ,2) as total_paid_amount
		from order_payments as op
	group by op.order_id
) 

select  o.order_id,
		o.customer_id,
		o.order_status,
		o.order_purchase_timestamp as purchase_timestamp,
		isnull(oia.total_items,0) total_items,
		cast(o.order_purchase_timestamp as date) as purchase_date,
		isnull(oia.total_product_revenue,0) total_product_revenue,
		isnull(oia.total_freight_value,0) total_freight_value,
		isnull(opa.total_paid_amount,0) total_paid_amount,
		datediff(day, o.order_purchase_timestamp, o.order_delivered_customer_date) as actual_delivery_days,
		(case when o.order_delivered_customer_date > o.order_estimated_delivery_date then 1
			when o.order_delivered_customer_date is not null then 0 else null end) as is_late_delivery
	from orders as o
	left join order_item_agg as oia
		on o.order_id = oia.order_id
	left join order_payment_agg as opa
		on o.order_id = opa.order_id
	where not (o.order_status = 'delivered' and o.order_delivered_customer_date is null)
go


create or alter view vw_fact_orders_items as
select oi.order_id,
		oi.order_item_id,
		oi.product_id,
		oi.seller_id,
		o.customer_id,
		o.order_status,
		cast(o.order_purchase_timestamp as date) purchase_date,
		round(oi.price,2) as item_price,
		isnull(round(oi.freight_value,2),0) as freight_value,
		round((oi.price + isnull(oi.freight_value,0)),2) as total_item_value
	from order_items as oi
	inner join orders as o
		on oi.order_id = o.order_id
	where not (o.order_status = 'delivered' and o.order_delivered_customer_date is null)
go

create or alter view vw_dim_customers as
select c.customer_id,
		c.customer_unique_id,
		c.customer_zip_code_prefix,
		UPPER(TRIM(c.customer_city)) as customer_city,
		UPPER(TRIM(c.customer_state)) as customer_state,
		CASE 
			WHEN UPPER(TRIM(c.customer_state)) IN ('AC', 'AM', 'AP', 'PA', 'RO', 'RR', 'TO') THEN 'North'
			WHEN UPPER(TRIM(c.customer_state)) IN ('AL', 'BA', 'CE', 'MA', 'PB', 'PE', 'PI', 'RN', 'SE') THEN 'Northeast'
			WHEN UPPER(TRIM(c.customer_state)) IN ('DF', 'GO', 'MS', 'MT') THEN 'Central-West'
			WHEN UPPER(TRIM(c.customer_state)) IN ('ES', 'MG', 'RJ', 'SP') THEN 'Southeast'
			WHEN UPPER(TRIM(c.customer_state)) IN ('PR', 'RS', 'SC') THEN 'South'
			ELSE 'Unknown' END as region
	from customers as c
go

create or alter view vw_dim_products as
select p.product_id,
		isnull(REPLACE(p.product_category_name, '_',' '),'uncategorized') as category_name,
		p.product_weight_g,
		case when p.product_weight_g is null then 'unknow'
			when p.product_weight_g < 1000 then 'light'
			when p.product_weight_g between 1000 and 5000 then 'medium'
			else 'heavy' end as weight_tier
	from products as p
go

select 'vw_fact_orders' as source_name, count(*) as row_cnt, round(sum(vfo.total_product_revenue),2) as total_rev from vw_fact_orders as vfo;
select 'vw_fact_orders_items' as source_name, count(*) as row_cnt, round(sum(vfoi.item_price),2) as total_rev from vw_fact_orders_items as vfoi;
go

