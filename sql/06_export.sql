.bail on
.headers on
.mode csv
.once data/order_summary.csv
SELECT * FROM order_summary_export ORDER BY order_id;
.once data/seller_orders.csv
SELECT * FROM seller_orders_export ORDER BY order_id,seller_id;
