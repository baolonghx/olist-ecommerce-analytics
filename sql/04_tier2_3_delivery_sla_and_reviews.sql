use olist
go
--Tier 1: Data Profiling
select count(*) as total_reviews,
        count(distinct order_id) as distinct_reviews,
        count(*) - count(distinct order_id) as duplicate_reviews
    from order_review
go
-- Tier 2: View SLA  and Reviews
create or alter view vw_order_reviews_sla as 
    with dedup_reviews as 
    (
        select order_id,
                ROW_NUMBER() over (partition by order_id order by review_creation_date desc, review_id desc) as rn,
                review_score
            from order_review
    ), sla_ana as
    (
        select dr.order_id,
                vo.customer_id,
                vo.purchase_date,
                vo.total_product_revenue as total_product_revenue,
                vo.actual_delivery_days,
                datediff(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) as delay_days,
                case when datediff(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) <= -4 then '1. Early (>3 days)'
                    when datediff(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) between -3 and -1 then '2. Early (1-3 days)'
                    when datediff(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) = 0 then '3. On_time (0 days)'
                    when datediff(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) between 1 and 3 then '4. Late (1-3 days)'
                    when datediff(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) >= 4 then '5. Late (>3 days)'
                    else '6. Unknown'
                end as sla_status,
                dr.review_score
            from vw_fact_orders as vo
            inner join dedup_reviews as dr
                on vo.order_id = dr.order_id
            inner join orders as o
                on o.order_id = vo.order_id
            where dr.rn = 1
                and o.order_status = 'delivered'
                
    ) select * from sla_ana 
    go
select * from vw_order_reviews_sla order by sla_status asc
go
-- Tier 3: SLA Analytical & Reviews
select vs.sla_status, 
        count(vs.order_id) as reviews_orders,
        round(count(vs.order_id)*100.0/sum(count(vs.order_id)) over(),2) as order_share_pct,
        round(avg(vs.review_score*1.0),2) as avg_review_score,
        round(sum(case when vs.review_score <= 2 then 1 else 0 end)*100.0/count(vs.order_id),2) as bad_review_pct_on_sla,
        round(sum(case when vs.review_score <= 2 then 1 else 0 end)*100.0/sum(count(vs.order_id)) over (),2) as bad_review_pct_on_total
    from vw_order_reviews_sla as vs
    where vs.review_score is not null
    group by vs.sla_status
    order by vs.sla_status asc