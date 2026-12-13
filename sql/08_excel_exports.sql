-- Optional workbook refresh projections. Run from the project root against marketplace.sqlite.
-- Keep the validated Phase 1 CSVs unchanged. Redirect these query results to new refresh files.
SELECT e.*,
       upper(substr(order_status,1,1)) || substr(order_status,2) AS status_label,
       CASE WHEN order_status='delivered' THEN item_price END AS delivered_gmv,
       CASE WHEN delivery_measurable<>1 THEN 'Outside measurable cohort'
            WHEN is_late=1 THEN 'Late' ELSE 'On time' END AS delivery_group
FROM order_summary_export e ORDER BY order_id;

SELECT e.*,
       CASE WHEN order_status='delivered' THEN item_price END AS delivered_gmv,
       order_id || '|' || seller_id AS seller_order_key
FROM seller_orders_export e ORDER BY order_id,seller_id;
