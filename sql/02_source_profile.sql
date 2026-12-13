SELECT 'raw_customers_dataset' AS source_table, count(*) AS rows,
  sum(nullif(trim(customer_id), '') IS NULL) AS missing_customer_id,
  sum(nullif(trim(customer_unique_id), '') IS NULL) AS missing_customer_unique_id,
  sum(nullif(trim(customer_zip_code_prefix), '') IS NULL) AS missing_customer_zip_code_prefix,
  sum(nullif(trim(customer_city), '') IS NULL) AS missing_customer_city,
  sum(nullif(trim(customer_state), '') IS NULL) AS missing_customer_state
FROM raw_customers_dataset;
SELECT 'raw_customers_dataset' AS source_table, count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM raw_customers_dataset)) AS duplicate_full_rows FROM raw_customers_dataset;

SELECT 'raw_geolocation_dataset' AS source_table, count(*) AS rows,
  sum(nullif(trim(geolocation_zip_code_prefix), '') IS NULL) AS missing_geolocation_zip_code_prefix,
  sum(nullif(trim(geolocation_lat), '') IS NULL) AS missing_geolocation_lat,
  sum(nullif(trim(geolocation_lng), '') IS NULL) AS missing_geolocation_lng,
  sum(nullif(trim(geolocation_city), '') IS NULL) AS missing_geolocation_city,
  sum(nullif(trim(geolocation_state), '') IS NULL) AS missing_geolocation_state
FROM raw_geolocation_dataset;
SELECT 'raw_geolocation_dataset' AS source_table, count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM raw_geolocation_dataset)) AS duplicate_full_rows FROM raw_geolocation_dataset;

SELECT 'raw_order_items_dataset' AS source_table, count(*) AS rows,
  sum(nullif(trim(order_id), '') IS NULL) AS missing_order_id,
  sum(nullif(trim(order_item_id), '') IS NULL) AS missing_order_item_id,
  sum(nullif(trim(product_id), '') IS NULL) AS missing_product_id,
  sum(nullif(trim(seller_id), '') IS NULL) AS missing_seller_id,
  sum(nullif(trim(shipping_limit_date), '') IS NULL) AS missing_shipping_limit_date,
  sum(nullif(trim(price), '') IS NULL) AS missing_price,
  sum(nullif(trim(freight_value), '') IS NULL) AS missing_freight_value
FROM raw_order_items_dataset;
SELECT 'raw_order_items_dataset' AS source_table, count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM raw_order_items_dataset)) AS duplicate_full_rows FROM raw_order_items_dataset;

SELECT 'raw_order_payments_dataset' AS source_table, count(*) AS rows,
  sum(nullif(trim(order_id), '') IS NULL) AS missing_order_id,
  sum(nullif(trim(payment_sequential), '') IS NULL) AS missing_payment_sequential,
  sum(nullif(trim(payment_type), '') IS NULL) AS missing_payment_type,
  sum(nullif(trim(payment_installments), '') IS NULL) AS missing_payment_installments,
  sum(nullif(trim(payment_value), '') IS NULL) AS missing_payment_value
FROM raw_order_payments_dataset;
SELECT 'raw_order_payments_dataset' AS source_table, count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM raw_order_payments_dataset)) AS duplicate_full_rows FROM raw_order_payments_dataset;

SELECT 'raw_order_reviews_dataset' AS source_table, count(*) AS rows,
  sum(nullif(trim(review_id), '') IS NULL) AS missing_review_id,
  sum(nullif(trim(order_id), '') IS NULL) AS missing_order_id,
  sum(nullif(trim(review_score), '') IS NULL) AS missing_review_score,
  sum(nullif(trim(review_comment_title), '') IS NULL) AS missing_review_comment_title,
  sum(nullif(trim(review_comment_message), '') IS NULL) AS missing_review_comment_message,
  sum(nullif(trim(review_creation_date), '') IS NULL) AS missing_review_creation_date,
  sum(nullif(trim(review_answer_timestamp), '') IS NULL) AS missing_review_answer_timestamp
FROM raw_order_reviews_dataset;
SELECT 'raw_order_reviews_dataset' AS source_table, count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM raw_order_reviews_dataset)) AS duplicate_full_rows FROM raw_order_reviews_dataset;

SELECT 'raw_orders_dataset' AS source_table, count(*) AS rows,
  sum(nullif(trim(order_id), '') IS NULL) AS missing_order_id,
  sum(nullif(trim(customer_id), '') IS NULL) AS missing_customer_id,
  sum(nullif(trim(order_status), '') IS NULL) AS missing_order_status,
  sum(nullif(trim(order_purchase_timestamp), '') IS NULL) AS missing_order_purchase_timestamp,
  sum(nullif(trim(order_approved_at), '') IS NULL) AS missing_order_approved_at,
  sum(nullif(trim(order_delivered_carrier_date), '') IS NULL) AS missing_order_delivered_carrier_date,
  sum(nullif(trim(order_delivered_customer_date), '') IS NULL) AS missing_order_delivered_customer_date,
  sum(nullif(trim(order_estimated_delivery_date), '') IS NULL) AS missing_order_estimated_delivery_date
FROM raw_orders_dataset;
SELECT 'raw_orders_dataset' AS source_table, count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM raw_orders_dataset)) AS duplicate_full_rows FROM raw_orders_dataset;

SELECT 'raw_product_category_name_translation' AS source_table, count(*) AS rows,
  sum(nullif(trim(product_category_name), '') IS NULL) AS missing_product_category_name,
  sum(nullif(trim(product_category_name_english), '') IS NULL) AS missing_product_category_name_english
FROM raw_product_category_name_translation;
SELECT 'raw_product_category_name_translation' AS source_table, count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM raw_product_category_name_translation)) AS duplicate_full_rows FROM raw_product_category_name_translation;

SELECT 'raw_products_dataset' AS source_table, count(*) AS rows,
  sum(nullif(trim(product_id), '') IS NULL) AS missing_product_id,
  sum(nullif(trim(product_category_name), '') IS NULL) AS missing_product_category_name,
  sum(nullif(trim(product_name_lenght), '') IS NULL) AS missing_product_name_lenght,
  sum(nullif(trim(product_description_lenght), '') IS NULL) AS missing_product_description_lenght,
  sum(nullif(trim(product_photos_qty), '') IS NULL) AS missing_product_photos_qty,
  sum(nullif(trim(product_weight_g), '') IS NULL) AS missing_product_weight_g,
  sum(nullif(trim(product_length_cm), '') IS NULL) AS missing_product_length_cm,
  sum(nullif(trim(product_height_cm), '') IS NULL) AS missing_product_height_cm,
  sum(nullif(trim(product_width_cm), '') IS NULL) AS missing_product_width_cm
FROM raw_products_dataset;
SELECT 'raw_products_dataset' AS source_table, count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM raw_products_dataset)) AS duplicate_full_rows FROM raw_products_dataset;

SELECT 'raw_sellers_dataset' AS source_table, count(*) AS rows,
  sum(nullif(trim(seller_id), '') IS NULL) AS missing_seller_id,
  sum(nullif(trim(seller_zip_code_prefix), '') IS NULL) AS missing_seller_zip_code_prefix,
  sum(nullif(trim(seller_city), '') IS NULL) AS missing_seller_city,
  sum(nullif(trim(seller_state), '') IS NULL) AS missing_seller_state
FROM raw_sellers_dataset;
SELECT 'raw_sellers_dataset' AS source_table, count(*) - (SELECT count(*) FROM (SELECT DISTINCT * FROM raw_sellers_dataset)) AS duplicate_full_rows FROM raw_sellers_dataset;
