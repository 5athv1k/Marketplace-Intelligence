# Source and dictionary

The nine original Olist CSVs were already present in `archive-2/`. The local snapshot is identified by its [SHA-256 manifest](source-sha256.txt) and original file modification date of 1 October 2021. The local archive has no version manifest, so the exact upstream version number remains unverified. [Kaggle source and CC BY-NC-SA 4.0 license](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

## Raw grain

| Source | Rows | Grain |
|---|---:|---|
| Customers | 99,441 | Customer record, keyed by customer_id |
| Geolocation | 1,000,163 | ZIP prefix observation, with duplicate records |
| Order items | 112,650 | Order ID and line number |
| Payments | 103,886 | Order ID and payment sequence |
| Reviews | 99,224 | Review ID and order ID |
| Orders | 99,441 | Order ID |
| Products | 32,951 | Product ID |
| Sellers | 3,095 | Seller ID |
| Category translation | 71 | Portuguese category name |

Staging columns preserve source text, including leading zeros. [Source profile](../reports/source_profile.txt) records blanks by column. [Quality report](../reports/quality.txt) records logical types and relationships. Orders, items, customers, sellers and reviews drive the metrics.

## Analytical columns

| Columns | Type and meaning |
|---|---|
| order_id, customer_id, customer_unique_id, seller_id, review_id | Text identifiers. customer_id identifies a customer record. customer_unique_id links purchases by the same observed buyer. |
| customer_state, seller_state, order_status | Text. State represents the corresponding customer or seller record. |
| purchase_timestamp, review_answer_timestamp | Local source timestamps in ISO format. |
| purchase_date, actual_delivery_date, estimated_delivery_date | ISO calendar dates. Purchase date is the reporting basis. |
| purchase_month | YYYY-MM derived from purchase date. |
| invalid_delivery_date, delivery_measurable | Integer flags. The former identifies actual timestamp before purchase. The latter requires delivered status and usable purchase, actual and estimated timestamps. |
| on_time, is_late | Integer flags, blank when delivery is ineligible. Same calendar day as estimate counts as on time. |
| late_days, delivery_days | Integer calendar days. late_days is positive for measurable late deliveries only. delivery_days is purchase-to-delivery duration for delivered orders with valid actual and purchase timestamps. |
| item_count, seller_count | Line count at the row's grain and seller count across the whole order, respectively. No matched items yields blank on Orders. |
| item_price, freight_value | Decimal BRL in CSV, integer centavos in SQLite. Each amount is blank when any contributing line is unknown, or the order has no items. Explicit zero freight is preserved. |
| review_score | Integer 1–5 from the chosen review. Blank if no eligible review. |
| order_count | Integer 1. Sum within the table's grain. Seller counts across sellers can include the same order more than once. |

Orders contains buyer and review fields and delivery duration. SellerOrders contains seller ID/state and attributed line amounts, with inherited order-level delivery and status. Blank analytical CSV values represent SQL NULL.
