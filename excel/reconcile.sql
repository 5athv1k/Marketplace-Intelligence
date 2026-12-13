.bail on
.mode box
PRAGMA temp_store=MEMORY;
.import --csv data/order_summary.csv excel_orders
.import --csv data/seller_orders.csv excel_sellers

-- Import only into the in-memory connection. Attach the Phase 1 database read-only.
ATTACH DATABASE 'file:data/marketplace.sqlite?mode=ro' AS phase1;

WITH
scopes(scope, start_date, end_date, state) AS (
  VALUES ('Full period','2016-09-04','2018-10-17',NULL),
         ('August 2018','2018-08-01','2018-08-31',NULL),
         ('SP full period','2016-09-04','2018-10-17','SP')
),
csv_results AS (
  SELECT scope, sum(order_count) AS orders,
         sum(round(item_price*100)) FILTER (WHERE order_status='delivered' AND item_price<>'') AS gmv_cents,
         sum(order_status='canceled') AS canceled, sum(delivery_measurable) AS measurable,
         sum(on_time) AS on_time, sum(is_late) AS late
  FROM scopes JOIN excel_orders
  ON purchase_date BETWEEN start_date AND end_date AND (state IS NULL OR state=customer_state)
  GROUP BY scope
),
sql_results AS (
  SELECT scope, count(*) AS orders,
         sum(item_price_cents) FILTER (WHERE order_status='delivered') AS gmv_cents,
         sum(order_status='canceled') AS canceled, sum(delivery_measurable) AS measurable,
         sum(on_time) AS on_time, sum(is_late) AS late
  FROM scopes JOIN phase1.order_summary
  ON purchase_date BETWEEN start_date AND end_date AND (state IS NULL OR state=customer_state)
  GROUP BY scope
)
SELECT c.scope, c.orders, printf('%.2f',c.gmv_cents/100.0) AS delivered_gmv_brl,
       c.canceled, c.measurable, c.on_time, c.late,
       round(100.0*c.on_time/c.measurable,6) AS on_time_pct,
       CASE WHEN c.orders=s.orders AND c.gmv_cents=s.gmv_cents
          AND c.canceled=s.canceled AND c.measurable=s.measurable
          AND c.on_time=s.on_time AND c.late=s.late THEN 'PASS' ELSE 'FAIL' END AS csv_vs_sql
FROM csv_results c JOIN sql_results s USING(scope)
ORDER BY CASE c.scope WHEN 'Full period' THEN 1 WHEN 'August 2018' THEN 2 ELSE 3 END;

SELECT 'Order rows' AS measure, count(*) AS csv_actual,
       (SELECT count(*) FROM phase1.order_summary) AS sqlite_expected
FROM excel_orders
UNION ALL SELECT 'Seller-order rows', count(*), (SELECT count(*) FROM phase1.seller_orders) FROM excel_sellers
UNION ALL SELECT 'Distinct seller IDs', count(DISTINCT seller_id),
  (SELECT count(DISTINCT seller_id) FROM phase1.seller_orders) FROM excel_sellers
UNION ALL SELECT 'Distinct customer states', count(DISTINCT customer_state),
  (SELECT count(DISTINCT customer_state) FROM phase1.order_summary) FROM excel_orders
UNION ALL SELECT 'Seller delivered GMV in centavos',
  sum(round(item_price*100)) FILTER (WHERE order_status='delivered'),
  (SELECT sum(item_price_cents) FROM phase1.seller_orders WHERE order_status='delivered') FROM excel_sellers;

WITH records AS (
  SELECT 'CSV' AS layer, CAST(is_late AS INTEGER) AS late, nullif(review_score,'') AS score
  FROM excel_orders WHERE delivery_measurable=1
  UNION ALL
  SELECT 'SQLite', is_late, review_score FROM phase1.order_summary WHERE delivery_measurable=1
)
SELECT layer, CASE late WHEN 1 THEN 'Late' ELSE 'On time' END AS delivery_group,
       count(*) AS measurable, count(score) AS reviewed, round(avg(score),6) AS mean_score,
       median(score) AS median_score
FROM records GROUP BY layer, late ORDER BY late, layer;

WITH durations AS (
  SELECT 'CSV' AS layer, delivery_days AS days FROM excel_orders WHERE delivery_days<>''
  UNION ALL
  SELECT 'SQLite', delivery_days FROM phase1.order_summary WHERE delivery_days IS NOT NULL
), moments AS (
  SELECT layer,count(*) AS n, avg(days) AS mean_days,
         avg(1.0*days*days) AS mean_square, median(days) AS median_days,
         percentile_cont(days,0.25) AS q1, percentile_cont(days,0.75) AS q3,
         percentile_cont(days,0.90) AS p90
  FROM durations GROUP BY layer
)
SELECT layer,n,round(mean_days,6) AS mean_days,median_days,
       round(sqrt((mean_square-mean_days*mean_days)*n/(n-1)),6) AS sample_sd,
       q1,q3,q3-q1 AS iqr,q3+1.5*(q3-q1) AS upper_fence,p90 FROM moments;
