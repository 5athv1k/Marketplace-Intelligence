PRAGMA integrity_check;
SELECT 'orders (order_id)' AS candidate_key, count(*) AS duplicate_key_groups, coalesce(sum(n - 1),0) AS extra_rows
FROM (SELECT count(*) AS n FROM raw_orders_dataset GROUP BY order_id HAVING count(*) > 1);
SELECT 'customers (customer_id)' AS candidate_key, count(*) AS duplicate_key_groups, coalesce(sum(n - 1),0) AS extra_rows
FROM (SELECT count(*) AS n FROM raw_customers_dataset GROUP BY customer_id HAVING count(*) > 1);
SELECT 'order_items (order_id,order_item_id)' AS candidate_key, count(*) AS duplicate_key_groups, coalesce(sum(n - 1),0) AS extra_rows
FROM (SELECT count(*) AS n FROM raw_order_items_dataset GROUP BY order_id,order_item_id HAVING count(*) > 1);
SELECT 'order_payments (order_id,payment_sequential)' AS candidate_key, count(*) AS duplicate_key_groups, coalesce(sum(n - 1),0) AS extra_rows
FROM (SELECT count(*) AS n FROM raw_order_payments_dataset GROUP BY order_id,payment_sequential HAVING count(*) > 1);
SELECT 'order_reviews (review_id,order_id)' AS candidate_key, count(*) AS duplicate_key_groups, coalesce(sum(n - 1),0) AS extra_rows
FROM (SELECT count(*) AS n FROM raw_order_reviews_dataset GROUP BY review_id,order_id HAVING count(*) > 1);
SELECT 'products (product_id)' AS candidate_key, count(*) AS duplicate_key_groups, coalesce(sum(n - 1),0) AS extra_rows
FROM (SELECT count(*) AS n FROM raw_products_dataset GROUP BY product_id HAVING count(*) > 1);
SELECT 'sellers (seller_id)' AS candidate_key, count(*) AS duplicate_key_groups, coalesce(sum(n - 1),0) AS extra_rows
FROM (SELECT count(*) AS n FROM raw_sellers_dataset GROUP BY seller_id HAVING count(*) > 1);
SELECT 'product_category_name_translation (product_category_name)' AS candidate_key, count(*) AS duplicate_key_groups, coalesce(sum(n - 1),0) AS extra_rows
FROM (SELECT count(*) AS n FROM raw_product_category_name_translation GROUP BY product_category_name HAVING count(*) > 1);
SELECT 'orders -> customers' AS relationship, count(*) AS unmatched_rows
FROM raw_orders_dataset a LEFT JOIN (SELECT DISTINCT customer_id FROM raw_customers_dataset) b ON a.customer_id=b.customer_id
WHERE nullif(trim(a.customer_id),'') IS NOT NULL AND b.customer_id IS NULL;
SELECT 'order_items -> orders' AS relationship, count(*) AS unmatched_rows
FROM raw_order_items_dataset a LEFT JOIN (SELECT DISTINCT order_id FROM raw_orders_dataset) b ON a.order_id=b.order_id
WHERE nullif(trim(a.order_id),'') IS NOT NULL AND b.order_id IS NULL;
SELECT 'order_reviews -> orders' AS relationship, count(*) AS unmatched_rows
FROM raw_order_reviews_dataset a LEFT JOIN (SELECT DISTINCT order_id FROM raw_orders_dataset) b ON a.order_id=b.order_id
WHERE nullif(trim(a.order_id),'') IS NOT NULL AND b.order_id IS NULL;
SELECT 'order_payments -> orders' AS relationship, count(*) AS unmatched_rows
FROM raw_order_payments_dataset a LEFT JOIN (SELECT DISTINCT order_id FROM raw_orders_dataset) b ON a.order_id=b.order_id
WHERE nullif(trim(a.order_id),'') IS NOT NULL AND b.order_id IS NULL;
SELECT 'order_items -> sellers' AS relationship, count(*) AS unmatched_rows
FROM raw_order_items_dataset a LEFT JOIN (SELECT DISTINCT seller_id FROM raw_sellers_dataset) b ON a.seller_id=b.seller_id
WHERE nullif(trim(a.seller_id),'') IS NOT NULL AND b.seller_id IS NULL;
SELECT 'order_items -> products' AS relationship, count(*) AS unmatched_rows
FROM raw_order_items_dataset a LEFT JOIN (SELECT DISTINCT product_id FROM raw_products_dataset) b ON a.product_id=b.product_id
WHERE nullif(trim(a.product_id),'') IS NOT NULL AND b.product_id IS NULL;
SELECT 'products -> product_category_name_translation' AS relationship, count(*) AS unmatched_rows
FROM raw_products_dataset a LEFT JOIN (SELECT DISTINCT product_category_name FROM raw_product_category_name_translation) b ON a.product_category_name=b.product_category_name
WHERE nullif(trim(a.product_category_name),'') IS NOT NULL AND b.product_category_name IS NULL;
SELECT 'customers -> geolocation' AS relationship, count(*) AS unmatched_rows
FROM raw_customers_dataset a LEFT JOIN (SELECT DISTINCT geolocation_zip_code_prefix FROM raw_geolocation_dataset) b ON a.customer_zip_code_prefix=b.geolocation_zip_code_prefix
WHERE nullif(trim(a.customer_zip_code_prefix),'') IS NOT NULL AND b.geolocation_zip_code_prefix IS NULL;
SELECT 'sellers -> geolocation' AS relationship, count(*) AS unmatched_rows
FROM raw_sellers_dataset a LEFT JOIN (SELECT DISTINCT geolocation_zip_code_prefix FROM raw_geolocation_dataset) b ON a.seller_zip_code_prefix=b.geolocation_zip_code_prefix
WHERE nullif(trim(a.seller_zip_code_prefix),'') IS NOT NULL AND b.geolocation_zip_code_prefix IS NULL;
SELECT field, count(*) AS rows, sum(nullif(trim(raw_value),'') IS NULL) AS missing,
       count(nullif(trim(raw_value),'')) - count(valid_timestamp) AS malformed,
       min(valid_timestamp) AS first_timestamp, max(valid_timestamp) AS last_timestamp
FROM checked_timestamps GROUP BY field ORDER BY field;

SELECT sum(CAST(price AS REAL) < 0) AS negative_price, sum(item_price_cents = 0) AS zero_price,
       sum(CAST(freight_value AS REAL) < 0) AS negative_freight, sum(freight_cents = 0) AS zero_freight,
       sum(item_price_cents IS NULL AND nullif(trim(price),'') IS NOT NULL) AS rejected_price,
       sum(freight_cents IS NULL AND nullif(trim(freight_value),'') IS NOT NULL) AS rejected_freight,
       sum(order_item_id = '' OR order_item_id GLOB '*[^0-9]*' OR CAST(order_item_id AS INTEGER) < 1) AS invalid_item_sequence
FROM raw_order_items_dataset JOIN items USING (order_id,order_item_id);
SELECT count(*) AS invalid_review_scores FROM raw_order_reviews_dataset
WHERE review_score NOT IN ('1','2','3','4','5') AND nullif(trim(review_score),'') IS NOT NULL;
SELECT count(*) AS orders_with_multiple_reviews FROM
  (SELECT order_id FROM raw_order_reviews_dataset GROUP BY order_id HAVING count(*) > 1);
SELECT count(*) AS valid_latest_timestamp_ties FROM (
  SELECT r.order_id FROM raw_order_reviews_dataset r JOIN chosen_reviews c USING(order_id)
  WHERE r.review_answer_timestamp=c.review_answer_timestamp AND r.review_score IN ('1','2','3','4','5')
  GROUP BY r.order_id HAVING count(*) > 1
);

SELECT order_status, count(*) AS orders, sum(item_count IS NULL) AS no_items,
       sum(item_count IS NOT NULL AND (item_price_cents IS NULL OR freight_cents IS NULL)) AS incomplete_item_amounts,
       sum(order_id NOT IN (SELECT order_id FROM raw_order_reviews_dataset)) AS no_raw_review,
       sum(review_score IS NULL) AS no_valid_review, sum(seller_count > 1) AS multi_seller,
       sum(invalid_delivery_date) AS actual_before_purchase, sum(delivery_measurable) AS measurable
FROM order_summary GROUP BY order_status ORDER BY order_status;

SELECT 'source_items' AS layer, count(*) AS records, count(DISTINCT order_id) AS order_keys,
       count(*) AS item_lines, sum(item_price_cents) AS price_cents, sum(freight_cents) AS freight_cents FROM items
UNION ALL SELECT 'orders', count(*), count(DISTINCT order_id), sum(item_count), sum(item_price_cents), sum(freight_cents) FROM order_summary
UNION ALL SELECT 'seller_orders', count(*), count(DISTINCT order_id), sum(item_count), sum(item_price_cents), sum(freight_cents) FROM seller_orders;
SELECT count(*) AS orders_with_seller_reconciliation_difference
FROM order_summary o
JOIN (SELECT order_id, count(*) AS sellers, sum(item_count) AS items,
             sum(item_price_cents) AS price, sum(freight_cents) AS freight
      FROM seller_orders GROUP BY order_id) s USING(order_id)
WHERE o.seller_count IS NOT s.sellers OR o.item_count IS NOT s.items
   OR o.item_price_cents IS NOT s.price OR o.freight_cents IS NOT s.freight;
SELECT round((SELECT sum(CAST(price AS REAL)) FROM raw_order_items_dataset)*100)
            - (SELECT sum(item_price_cents) FROM order_summary) AS price_rounding_delta_cents,
       round((SELECT sum(CAST(freight_value AS REAL)) FROM raw_order_items_dataset)*100)
            - (SELECT sum(freight_cents) FROM order_summary) AS freight_rounding_delta_cents;

-- Check logical source types separately from the lossless TEXT staging declarations.
WITH identifiers AS (
  SELECT 'order_id' AS field, order_id AS value FROM raw_orders_dataset
  UNION ALL SELECT 'customer_id', customer_id FROM raw_customers_dataset
  UNION ALL SELECT 'customer_unique_id', customer_unique_id FROM raw_customers_dataset
  UNION ALL SELECT 'product_id', product_id FROM raw_products_dataset
  UNION ALL SELECT 'seller_id', seller_id FROM raw_sellers_dataset
  UNION ALL SELECT 'review_id', review_id FROM raw_order_reviews_dataset
), zip_prefixes AS (
  SELECT customer_zip_code_prefix AS value FROM raw_customers_dataset
  UNION ALL SELECT seller_zip_code_prefix FROM raw_sellers_dataset
  UNION ALL SELECT geolocation_zip_code_prefix FROM raw_geolocation_dataset
)
SELECT field, count(*) AS rows, sum(length(value) <> 32 OR value GLOB '*[^0-9a-f]*') AS invalid_type
FROM identifiers GROUP BY field
UNION ALL SELECT 'zip_prefix', count(*), sum(value NOT GLOB '[0-9][0-9][0-9][0-9][0-9]') FROM zip_prefixes;
SELECT count(*) AS unknown_statuses FROM raw_orders_dataset
WHERE order_status NOT IN ('approved','canceled','created','delivered','invoiced','processing','shipped','unavailable');
SELECT count(*) AS invalid_payment_values FROM raw_order_payments_dataset
WHERE payment_sequential = '' OR payment_sequential GLOB '*[^0-9]*'
   OR payment_installments = '' OR payment_installments GLOB '*[^0-9]*'
   OR printf('%.2f', CAST(payment_value AS REAL)) <> payment_value;
