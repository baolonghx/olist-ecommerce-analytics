use OLIST
go
--CUSTOMER RFM
create or alter view vw_customer_rfm as
with snapshot_date as
	(select DATEADD(day, 1, max(vo.purchase_date)) as snapshot_day
		from vw_fact_orders as vo
		where vo.order_status = 'delivered')
, customer_rfm_raw as
	(
		select  vc.customer_unique_id,
				max(vc.customer_state) as customer_state, 
				max(vc.region) as region,
				DATEDIFF(day, max(vo.purchase_date), sd.snapshot_day) as recency_days,
				round(sum(vo.total_product_revenue),2) as monetary,
				count(distinct vo.order_id) as frequency
			from vw_dim_customers as vc
			inner join vw_fact_orders as vo
				on vc.customer_id = vo.customer_id
			cross join snapshot_date as sd
			where vo.order_status = 'delivered'
			group by vc.customer_unique_id,
				sd.snapshot_day
	)  
, customer_rfm as 
	(
		select cr.customer_unique_id, cr.customer_state, cr.region, cr.monetary, cr.recency_days, cr.frequency,
			ntile(5) over (order by monetary asc) as m_score,
			ntile(5) over (order by recency_days desc) as r_score,
			case when cr.frequency = 1  then 1
				when cr.frequency = 2 then 3
				else 5 end as f_score
			from customer_rfm_raw as cr
			where cr.recency_days >= 0 and cr.monetary > 0 and cr.frequency > 0
	)
select cr.customer_unique_id, cr.customer_state, cr.region,cr.monetary, cr.recency_days, cr.frequency, cr.m_score, cr.r_score, cr.f_score,
			(case when (r_score>=4 and (f_score>=3 or m_score>=4)) then '1. Champions'
			 when (r_score>=4 and m_score<4) then '2. Recent & Promising' 
			 when (r_score <=2 and (m_score >=4 or f_score >=3)) then '3. At risk'
			 when (r_score =3) then '4. Needs Attention'
			 else '5.Hibernating/Lost' end) as rfm_segment
	from customer_rfm as cr
		group by cr.customer_unique_id, cr.customer_state,cr.monetary, cr.recency_days, cr.frequency, cr.region, cr.m_score, cr.r_score, cr.f_score,
			(case when (r_score>=4 and (f_score>=3 or m_score>=4)) then '1. Champions'
			 when (r_score>=4 and m_score<4) then '2. Recent & Promising' 
			 when (r_score <=2 and (m_score >=4 or f_score >=3)) then '3. At risk'
			 when (r_score =3) then '4. Needs Attention'
			 else '5.Hibernating/Lost' end)
go

create or alter view rfm_segments as 
	select rfm_segment, 
		count(*) as customer_count,
		round(count(*)*100.0/(sum(count(*)) over()),2) as customer_share_pct,
		round(sum(sum(monetary)) over (),2) as total_revenue,
		round(sum(monetary)*100.0/ sum(sum(monetary)) over (),2) as revenue_share_pct,
		round(avg(recency_days*1.0),2) as avg_recency_days,
		round(avg(monetary*1.0),2) as avg_monetary
	from vw_customer_rfm
	group by rfm_segment
go
