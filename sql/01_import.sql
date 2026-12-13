CREATE TABLE raw_customers_dataset (
  customer_id TEXT,
  customer_unique_id TEXT,
  customer_zip_code_prefix TEXT,
  customer_city TEXT,
  customer_state TEXT
) STRICT;
.import --csv --skip 1 archive-2/olist_customers_dataset.csv raw_customers_dataset

CREATE TABLE raw_geolocation_dataset (
  geolocation_zip_code_prefix TEXT,
  geolocation_lat TEXT,
  geolocation_lng TEXT,
  geolocation_city TEXT,
  geolocation_state TEXT
) STRICT;
.import --csv --skip 1 archive-2/olist_geolocation_dataset.csv raw_geolocation_dataset

CREATE TABLE raw_order_items_dataset (
  order_id TEXT,
  order_item_id TEXT,
  product_id TEXT,
  seller_id TEXT,
  shipping_limit_date TEXT,
  price TEXT,
  freight_value TEXT
) STRICT;
.import --csv --skip 1 archive-2/olist_order_items_dataset.csv raw_order_items_dataset

CREATE TABLE raw_order_payments_dataset (
  order_id TEXT,
  payment_sequential TEXT,
  payment_type TEXT,
  payment_installments TEXT,
  payment_value TEXT
) STRICT;
.import --csv --skip 1 archive-2/olist_order_payments_dataset.csv raw_order_payments_dataset

CREATE TABLE raw_order_reviews_dataset (
  review_id TEXT,
  order_id TEXT,
  review_score TEXT,
  review_comment_title TEXT,
  review_comment_message TEXT,
  review_creation_date TEXT,
  review_answer_timestamp TEXT
) STRICT;
.import --csv --skip 1 archive-2/olist_order_reviews_dataset.csv raw_order_reviews_dataset

CREATE TABLE raw_orders_dataset (
  order_id TEXT,
  customer_id TEXT,
  order_status TEXT,
  order_purchase_timestamp TEXT,
  order_approved_at TEXT,
  order_delivered_carrier_date TEXT,
  order_delivered_customer_date TEXT,
  order_estimated_delivery_date TEXT
) STRICT;
.import --csv --skip 1 archive-2/olist_orders_dataset.csv raw_orders_dataset

CREATE TABLE raw_product_category_name_translation (
  product_category_name TEXT,
  product_category_name_english TEXT
) STRICT;
.import --csv --skip 1 archive-2/product_category_name_translation.csv raw_product_category_name_translation

CREATE TABLE raw_products_dataset (
  product_id TEXT,
  product_category_name TEXT,
  product_name_lenght TEXT,
  product_description_lenght TEXT,
  product_photos_qty TEXT,
  product_weight_g TEXT,
  product_length_cm TEXT,
  product_height_cm TEXT,
  product_width_cm TEXT
) STRICT;
.import --csv --skip 1 archive-2/olist_products_dataset.csv raw_products_dataset

CREATE TABLE raw_sellers_dataset (
  seller_id TEXT,
  seller_zip_code_prefix TEXT,
  seller_city TEXT,
  seller_state TEXT
) STRICT;
.import --csv --skip 1 archive-2/olist_sellers_dataset.csv raw_sellers_dataset
