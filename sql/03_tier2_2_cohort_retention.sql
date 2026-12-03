--COHORT RETENTION
create or alter view vw_cohort_retention as
	with first_order_customer as
	(
		select distinct vc.customer_unique_id, 
			   first_value(DATEFROMPARTS(year(vo.purchase_date), month(vo.purchase_date),1)) over (
					partition by vc.customer_unique_id 
					order by vo.purchase_date asc) as first_order,
			   DATEFROMPARTS(year(vo.purchase_date), month(vo.purchase_date),1) as customer_activities 
			from vw_dim_customers as vc
			inner join vw_fact_orders as vo
				on vc.customer_id = vo.customer_id
			where vo.order_status = 'delivered'
	), cohort_index as
	(
		select foc.first_order,
				datediff(month, foc.first_order, foc.customer_activities) as cohort_index,
				count(foc.customer_unique_id) as active_customers
			from first_order_customer as foc
			where foc.first_order >= '2017-01-01'
			group by foc.first_order, datediff(month, foc.first_order, foc.customer_activities)
	) select ci.first_order as cohort_month, 
			ci.cohort_index as cohort_index, 
			first_value(ci.active_customers) over (partition by ci.first_order order by ci.cohort_index asc) as cohort_size,
			ci.active_customers as active_customers,
			round(ci.active_customers*100.0/nullif(first_value(ci.active_customers) over (partition by ci.first_order order by ci.cohort_index asc),0),2) as retention_rate_pct
		 from cohort_index as ci
	go
select * from vw_cohort_retention order by cohort_month asc, cohort_index asc
	

