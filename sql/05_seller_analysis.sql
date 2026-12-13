WITH seller_metrics AS (
  SELECT seller_id, seller_state, count(*) AS orders,
         sum(item_price_cents) FILTER (WHERE order_status='delivered') / 100.0 AS delivered_gmv_brl,
         count(*) FILTER (WHERE order_status='canceled') AS canceled,
         count(*) FILTER (WHERE order_status='delivered') AS delivered,
         sum(delivery_measurable) AS measurable, sum(is_late) AS late,
         avg(is_late) AS late_rate, avg(late_days) AS avg_late_days
  FROM seller_orders GROUP BY seller_id, seller_state
), eligible AS (
  SELECT *, rank() OVER (ORDER BY late_rate DESC) AS late_rate_rank
  FROM seller_metrics WHERE measurable >= 20
), thresholds AS (
  SELECT median(orders) AS median_volume, median(late_rate) AS median_late_rate,
         percentile_cont(late_rate,0.25) AS q1_late_rate,
         percentile_cont(late_rate,0.75) AS q3_late_rate, count(*) AS eligible_sellers
  FROM eligible
)
SELECT s.seller_id, s.seller_state, s.orders, s.delivered_gmv_brl, s.canceled,
       round(100.0*s.canceled/s.orders,4) AS cancellation_pct,
       s.delivered, s.measurable, s.late, round(100.0*s.late_rate,4) AS late_pct,
       round(s.avg_late_days,4) AS avg_late_days, e.late_rate_rank, t.*,
       CASE WHEN e.seller_id IS NULL THEN NULL
            WHEN s.orders>=t.median_volume AND s.late_rate>=t.median_late_rate THEN 'Prioritize operational investigation'
            WHEN s.late_rate>=t.median_late_rate THEN 'Monitor and review'
            WHEN s.orders>=t.median_volume THEN 'Identify successful practices'
            ELSE 'Routine monitoring' END AS intervention
FROM seller_metrics s LEFT JOIN eligible e USING(seller_id) CROSS JOIN thresholds t
ORDER BY e.late_rate_rank IS NULL, e.late_rate_rank, s.orders DESC, s.seller_id;
