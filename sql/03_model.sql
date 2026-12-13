-- Normalize dates only if they round-trip as valid canonical timestamps.
CREATE VIEW source_timestamps AS
SELECT 'purchase' AS field, order_id AS record_id, order_purchase_timestamp AS raw_value FROM raw_orders_dataset
UNION ALL SELECT 'approved', order_id, order_approved_at FROM raw_orders_dataset
UNION ALL SELECT 'carrier', order_id, order_delivered_carrier_date FROM raw_orders_dataset
UNION ALL SELECT 'actual', order_id, order_delivered_customer_date FROM raw_orders_dataset
UNION ALL SELECT 'estimated', order_id, order_estimated_delivery_date FROM raw_orders_dataset
UNION ALL SELECT 'shipping_limit', order_id, shipping_limit_date FROM raw_order_items_dataset
UNION ALL SELECT 'review_created', rowid, review_creation_date FROM raw_order_reviews_dataset
UNION ALL SELECT 'review_answered', rowid, review_answer_timestamp FROM raw_order_reviews_dataset;

CREATE VIEW checked_timestamps AS
SELECT *, CASE WHEN datetime(raw_value, '+0 seconds') = raw_value THEN raw_value END AS valid_timestamp
FROM source_timestamps;

CREATE VIEW items AS
SELECT order_id, seller_id, order_item_id, product_id,
       CASE WHEN price GLOB '[0-9]*' AND price NOT GLOB '*[^0-9.]*'
                  AND printf('%.2f', CAST(price AS REAL)) = price
            THEN CAST(replace(price, '.', '') AS INTEGER) END AS item_price_cents,
       CASE WHEN freight_value GLOB '[0-9]*' AND freight_value NOT GLOB '*[^0-9.]*'
                  AND printf('%.2f', CAST(freight_value AS REAL)) = freight_value
            THEN CAST(replace(freight_value, '.', '') AS INTEGER) END AS freight_cents
FROM raw_order_items_dataset;

CREATE VIEW chosen_reviews AS
WITH ranked AS (
  SELECT r.order_id, r.review_id, CAST(r.review_score AS INTEGER) AS review_score,
         t.valid_timestamp AS review_answer_timestamp,
         row_number() OVER (
           PARTITION BY r.order_id
           ORDER BY t.valid_timestamp DESC, r.review_id ASC, r.rowid ASC
         ) AS review_rank
  FROM raw_order_reviews_dataset r
  JOIN checked_timestamps t ON t.field = 'review_answered' AND t.record_id = r.rowid
  WHERE r.review_score IN ('1','2','3','4','5') AND t.valid_timestamp IS NOT NULL
)
SELECT order_id, review_id, review_score, review_answer_timestamp FROM ranked WHERE review_rank = 1;

CREATE TABLE order_summary AS
WITH item_totals AS (
  SELECT order_id, count(*) AS item_count, count(DISTINCT seller_id) AS seller_count,
         CASE WHEN count(item_price_cents) = count(*) THEN sum(item_price_cents) END AS item_price_cents,
         CASE WHEN count(freight_cents) = count(*) THEN sum(freight_cents) END AS freight_cents
  FROM items GROUP BY order_id
), order_dates AS (
  SELECT record_id AS order_id,
         max(CASE WHEN field = 'purchase' THEN valid_timestamp END) AS purchase_timestamp,
         max(CASE WHEN field = 'actual' THEN valid_timestamp END) AS actual_timestamp,
         max(CASE WHEN field = 'estimated' THEN valid_timestamp END) AS estimated_timestamp
  FROM checked_timestamps
  WHERE field IN ('purchase','actual','estimated')
  GROUP BY record_id
), delivery AS (
  SELECT o.order_id, o.order_status, d.purchase_timestamp, o.customer_id,
         date(d.actual_timestamp) AS actual_delivery_date,
         date(d.estimated_timestamp) AS estimated_delivery_date,
         CASE WHEN d.actual_timestamp < d.purchase_timestamp THEN 1 ELSE 0 END AS invalid_delivery_date,
         CASE WHEN o.order_status = 'delivered' AND d.actual_timestamp >= d.purchase_timestamp
                   AND d.estimated_timestamp IS NOT NULL
              THEN CAST(julianday(date(d.actual_timestamp)) - julianday(date(d.estimated_timestamp)) AS INTEGER)
         END AS delivery_variance_days,
         CASE WHEN o.order_status = 'delivered' AND d.actual_timestamp >= d.purchase_timestamp
              THEN CAST(julianday(date(d.actual_timestamp)) - julianday(date(d.purchase_timestamp)) AS INTEGER)
         END AS delivery_days
  FROM raw_orders_dataset o JOIN order_dates d USING (order_id)
)
SELECT d.order_id, d.customer_id, c.customer_unique_id, c.customer_state, d.order_status,
       d.purchase_timestamp, date(d.purchase_timestamp) AS purchase_date,
       substr(d.purchase_timestamp, 1, 7) AS purchase_month,
       d.actual_delivery_date, d.estimated_delivery_date, d.invalid_delivery_date,
       (d.delivery_variance_days IS NOT NULL) AS delivery_measurable,
       (d.delivery_variance_days <= 0) AS on_time,
       (d.delivery_variance_days > 0) AS is_late,
       CASE WHEN d.delivery_variance_days > 0 THEN d.delivery_variance_days END AS late_days,
       d.delivery_days, i.item_count, i.seller_count, i.item_price_cents, i.freight_cents,
       r.review_score, r.review_id, r.review_answer_timestamp, 1 AS order_count
FROM delivery d
LEFT JOIN raw_customers_dataset c USING (customer_id)
LEFT JOIN item_totals i USING (order_id)
LEFT JOIN chosen_reviews r USING (order_id);
CREATE UNIQUE INDEX order_summary_key ON order_summary(order_id);

CREATE TABLE seller_orders AS
WITH seller_totals AS (
  SELECT order_id, seller_id, count(*) AS item_count,
         CASE WHEN count(item_price_cents) = count(*) THEN sum(item_price_cents) END AS item_price_cents,
         CASE WHEN count(freight_cents) = count(*) THEN sum(freight_cents) END AS freight_cents
  FROM items GROUP BY order_id, seller_id
)
SELECT i.order_id, i.seller_id, s.seller_state, o.customer_state, o.order_status,
       o.purchase_timestamp, o.purchase_date, o.purchase_month, o.actual_delivery_date,
       o.estimated_delivery_date, o.invalid_delivery_date, o.delivery_measurable, o.on_time,
       o.is_late, o.late_days, o.seller_count, i.item_count, i.item_price_cents,
       i.freight_cents, 1 AS order_count
FROM seller_totals i JOIN order_summary o USING (order_id)
LEFT JOIN raw_sellers_dataset s USING (seller_id);
CREATE UNIQUE INDEX seller_orders_key ON seller_orders(order_id,seller_id);

CREATE VIEW order_summary_export AS
SELECT order_id, customer_id, customer_unique_id, customer_state, order_status,
       purchase_timestamp, purchase_date, purchase_month, actual_delivery_date, estimated_delivery_date,
       invalid_delivery_date, delivery_measurable, on_time, is_late, late_days, delivery_days,
       item_count, seller_count,
       CASE WHEN item_price_cents IS NOT NULL THEN printf('%.2f',item_price_cents / 100.0) END AS item_price,
       CASE WHEN freight_cents IS NOT NULL THEN printf('%.2f',freight_cents / 100.0) END AS freight_value,
       review_score, review_id, review_answer_timestamp, order_count
FROM order_summary;

CREATE VIEW seller_orders_export AS
SELECT order_id, seller_id, seller_state, customer_state, order_status, purchase_timestamp,
       purchase_date, purchase_month, actual_delivery_date, estimated_delivery_date,
       invalid_delivery_date, delivery_measurable, on_time, is_late, late_days,
       seller_count, item_count,
       CASE WHEN item_price_cents IS NOT NULL THEN printf('%.2f',item_price_cents / 100.0) END AS item_price,
       CASE WHEN freight_cents IS NOT NULL THEN printf('%.2f',freight_cents / 100.0) END AS freight_value,
       order_count
FROM seller_orders;
