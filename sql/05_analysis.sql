-- Filter purchase_date and customer_state inside this input CTE to recalculate denominators.
WITH selected_orders AS (
  SELECT * FROM order_summary WHERE purchase_date BETWEEN '2016-09-04' AND '2018-10-17'
)
SELECT min(purchase_date) AS first_purchase, max(purchase_date) AS last_purchase,
       sum(order_count) AS total_orders,
       count(*) FILTER (WHERE order_status='delivered') AS delivered_orders,
       count(item_price_cents) FILTER (WHERE order_status='delivered') AS delivered_with_value,
       sum(item_price_cents) FILTER (WHERE order_status='delivered') / 100.0 AS delivered_gmv_brl,
       avg(item_price_cents) FILTER (WHERE order_status='delivered') / 100.0 AS aov_brl,
       count(*) FILTER (WHERE order_status='canceled') AS canceled_orders,
       100.0 * count(*) FILTER (WHERE order_status='canceled') / count(*) AS cancellation_pct,
       count(*) FILTER (WHERE order_status='unavailable') AS unavailable_orders,
       count(item_price_cents) FILTER (WHERE order_status='canceled') AS canceled_with_value,
       sum(item_price_cents) FILTER (WHERE order_status='canceled') / 100.0 AS canceled_value_brl,
       sum(delivery_measurable) AS measurable_delivered,
       sum(on_time) AS on_time_orders, 100.0 * avg(on_time) AS on_time_pct,
       sum(is_late) AS late_orders, avg(late_days) AS avg_late_days,
       count(review_score) AS reviewed_orders, avg(review_score) AS avg_review
FROM selected_orders;

WITH segments AS (
  SELECT 'Month' AS dimension, purchase_month AS segment, * FROM order_summary
  UNION ALL
  SELECT 'State', customer_state, * FROM order_summary
), bounds AS (
  SELECT min(purchase_date) AS first_date, max(purchase_date) AS last_date FROM order_summary
), metrics AS (
  SELECT dimension, segment, count(*) AS orders,
         sum(item_price_cents) FILTER (WHERE order_status='delivered') / 100.0 AS gmv_brl,
         count(*) FILTER (WHERE order_status='canceled') AS canceled,
         count(*) FILTER (WHERE order_status='delivered') AS delivered,
         sum(delivery_measurable) AS measurable, sum(is_late) AS late
  FROM segments GROUP BY dimension, segment
)
SELECT *,
       CASE WHEN dimension='Month' THEN
         CAST((segment=substr(first_date,1,7) AND substr(first_date,9,2)<>'01')
           OR (segment=substr(last_date,1,7) AND last_date<>date(last_date,'start of month','+1 month','-1 day'))
           AS INTEGER) END AS partial_boundary_month,
       round(100.0*canceled/orders,4) AS canceled_pct,
       round(100.0*measurable/delivered,4) AS delivery_coverage_pct,
       round(100.0*late/measurable,4) AS late_pct,
       CASE WHEN orders >= 20 THEN round(100.0*canceled/orders -
          (SELECT 100.0*avg(order_status='canceled') FROM order_summary),4) END AS cancel_delta_pp,
       CASE WHEN measurable >= 20 THEN round(100.0*late/measurable -
          (SELECT 100.0*avg(is_late) FROM order_summary),4) END AS late_delta_pp
FROM metrics CROSS JOIN bounds ORDER BY dimension, segment;

SELECT CASE WHEN is_late THEN 'Late' ELSE 'On time' END AS delivery_group,
       count(*) AS measurable_orders, count(review_score) AS reviewed_orders,
       round(avg(review_score),4) AS mean_review, median(review_score) AS median_review
FROM order_summary WHERE delivery_measurable=1 GROUP BY is_late;

WITH delivery_times AS (
  SELECT count(*) AS n, median(delivery_days) AS median_days, avg(delivery_days) AS mean_days,
         avg(1.0*delivery_days*delivery_days) AS mean_square,
         percentile_cont(delivery_days,0.25) AS q1_days,
         percentile_cont(delivery_days,0.75) AS q3_days,
         percentile_cont(delivery_days,0.90) AS p90_days
  FROM order_summary WHERE delivery_days IS NOT NULL
)
SELECT n, median_days, mean_days,
       sqrt(max(0,(mean_square-mean_days*mean_days)*n/(n-1))) AS sample_sd_days,
       q1_days, q3_days, q3_days-q1_days AS iqr_days,
       q3_days+1.5*(q3_days-q1_days) AS upper_iqr_fence_days, p90_days
FROM delivery_times;
