# Run and review the SQLite analysis

Run from the Marketplace-Intelligence root using the macOS SQLite CLI. Verified with SQLite 3.54.0. The statistics queries use SQLite builds with median, percentile_cont and sqrt enabled.

```sh
shasum -a 256 -c data/source-sha256.txt > reports/source_integrity.txt
sqlite3 -batch data/marketplace.sqlite < sql/00_run.sql
sqlite3 -batch -bail -box data/marketplace.sqlite < sql/02_source_profile.sql > reports/source_profile.txt
sqlite3 -batch -bail -box data/marketplace.sqlite < sql/04_quality.sql > reports/quality.txt
sqlite3 -batch -bail -box data/marketplace.sqlite < sql/05_analysis.sql > reports/analysis.txt
sqlite3 -batch -bail -cmd '.headers on' -cmd '.mode csv' data/marketplace.sqlite < sql/05_seller_analysis.sql > reports/seller_performance.csv
sqlite3 -batch data/marketplace.sqlite < sql/06_export.sql
sqlite3 -batch -box data/marketplace.sqlite < sql/07_verify_exports.sql > reports/export_validation.txt
```

The build command requires a fresh database filename. For a rehearsal change the database filename consistently across the commands. The export and report commands overwrite their generated files. The import reads CSV records with headers skipped and preserves the original files.

## Examples and practice

| Query | How it works and an example | Try it yourself |
|---|---|---|
| Source profile and keys | GROUP BY gathers identical keys and HAVING count(*) > 1 identifies duplicate groups. For items the key uses order ID and line number. | Run a duplicate check with order_id alone and explain why repetitions are expected. |
| Order summary | A CTE prepares one total per order before the LEFT JOIN. For an order with three items and two reviews, directly joining both source sets would create six rows. The prepared inputs yield one row. | Find an order with seller_count > 1 and trace its item rows through both SQL tables. |
| Chosen review | ROW_NUMBER starts at 1 for each order. Valid score and answer timestamp are required. Sort by latest answer, then ascending review ID, then original import row order. | Pick one order from the multiple-review check and manually sort its source records. |
| Delivery flags | CASE creates a delay only for an eligible delivered order. An estimate of 10 June and an actual delivery on 10 June at 20:00 produces zero calendar-day variance. The actual timestamp must also be at or after purchase. | Write a query counting measurable, on-time and late orders for SP. Verify that on-time plus late equals measurable. |
| KPI and segment comparisons | A date/state predicate sets the eligible purchases. Filtered aggregates select the KPI-specific subgroup. For cancellation, 625 is divided by all 99,441 orders. Segment percentage-point differences subtract the overall rate from the segment rate via subqueries. | Filter to August 2018 and confirm 84 canceled out of 6,512. |
| Seller ranking | RANK orders eligible sellers by late rate. At least 20 measurable deliveries are required. The eligible cohort's medians set volume and late-rate quadrants, with equality assigned to the high side. | Raise the threshold to 50 and see which sellers qualify and how the medians change. |
| Descriptive statistics | Median and interpolated percentiles use delivered orders with usable purchase and actual timestamps. Sample SD uses n−1. In the observed data the typical delivery was 10 days, with a P90 of 23 days. The seller quartiles are unweighted across eligible sellers. | Compute the delivery P90 by state for SP and RJ. |
| Reconciliation and export check | Compare centavo totals across item, order and seller grains. EXCEPT then compares every CSV row to its expected serialized values in both directions. The separate counts and key checks detect duplicate rows that set comparisons alone can miss. | Compare raw freight to freight grouped by order. Check that the total difference is zero cents. |

Time-series output flags observed boundary months cut short by the first or last purchase date. Sparse months, missing months and the September–October 2018 tail need coverage context before use in growth comparisons. The state/month report shows percentage-point comparisons only at 20 or more relevant observations, with raw denominators retained.
