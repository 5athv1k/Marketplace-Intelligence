# Phase 1 findings and validation

Purchase dates span 4 September 2016 through 17 October 2018. Currency is BRL. Rates below use the full selected purchase window. [SQL output](analysis.txt)

| Marketplace metric | Value | Basis |
|---|---:|---|
| Total orders | 99,441 | All statuses |
| Delivered GMV | R$13,221,498.11 | Item prices from 96,478 delivered orders, excluding freight |
| Average order value | R$137.04 | All 96,478 delivered orders had known item value |
| Cancellation rate | 0.63% | 625 canceled / 99,441 orders. Separately, 609 were unavailable. |
| Observed canceled order value | R$95,235.27 | 461 of 625 cancellations had known item prices (73.76%). Financial loss is unknown. |
| On-time delivery | 93.23% | 89,936 / 96,470 measurable delivered orders. Coverage was 96,470 / 96,478, or 99.99%. |
| Average late days | 10.62 days | 6,534 measurable deliveries after their estimated calendar day |
| Average review | 4.09 / 5 | 98,673 orders with a valid chosen review |

## Operations findings

1. **November 2017 led in delivered GMV and order volume.** It generated R$987,765.37 across 7,544 purchases of all statuses. Use that month as a historical capacity case and review the 904 late deliveries alongside the sales peak. The source window has partial boundary months and a sparse 2018 tail, so its final months are poor growth baselines. [Monthly SQL results](analysis.txt)
2. **São Paulo led states in volume and GMV.** Customers in SP placed 41,746 orders and generated R$5,067,633.16 in delivered GMV. Its scale produced 1,820 late deliveries at a 4.49% late rate. Rio de Janeiro produced 1,495 late deliveries at a 12.11% late rate (12,350 measurable). Investigate RJ for reliability and SP for the absolute backlog. Alagoas had a higher rate of 21.41% on 397 measurable orders, so keep counts alongside rates. [State SQL results](analysis.txt)
3. **March 2018 was a delivery hotspot.** 1,328 of 7,003 measurable deliveries were late (18.96%, 12.19 percentage points above the overall rate), and all delivered orders in that month were measurable. Compare order routes and promised delivery windows with adjacent months before assigning a cause. [Monthly SQL results](analysis.txt)
4. **August 2018 produced the most cancellations.** It had 84 of 6,512 purchases canceled (1.29%). SP contributed 327 of 625 cancellations across the full window, with a 0.78% state cancellation rate. Review the August cohort and SP separately before inferring a shared driver. The historical purchase tail is unusually sparse. [Monthly and state SQL results](analysis.txt)
5. **Late orders had lower ratings.** On-time reviewed orders averaged 4.29 with a median of 5 (89,443 reviews across 89,936 measurable orders). Late reviewed orders averaged 2.27 with a median of 1 (6,381 across 6,534). Review complaints from comparable purchase cohorts to investigate the association. These data alone cannot establish causation. [Review comparison](analysis.txt)
6. **221 sellers met the high-volume and high-late-rate investigation criteria.** Of 804 sellers with 20 or more measurable deliveries, the median volume was 54 orders and the median late rate was 5.26%. One eligible seller had 78 orders and 22 late out of 73 measurable (30.14%). Inspect its fulfillment context and shared orders before intervening. Seller delivery outcomes are attributed at the order level and cannot establish seller fault. [Seller analysis SQL](../sql/05_seller_analysis.sql)

The median delivered transit time was 10 calendar days, with a sample standard deviation of 9.56 days. Q1 was 7 days, Q3 was 16, the IQR was 9 and the 90th percentile was 23. The upper IQR fence was 29.5 days. Seller late-rate quartiles were 3.13% and 9.09% across the eligible cohort, weighting each seller equally. [Statistics](analysis.txt) · [Seller analysis SQL](../sql/05_seller_analysis.sql)

## Validation

- All nine source fingerprints matched. SQLite integrity check returned `ok`. The primary analytical join keys were complete and the candidate keys had zero duplicates. There were 261,831 duplicate geolocation records beyond the first copy, and ZIP prefix is not a unique key.
- Core joins had zero source-side orphans. There were 775 orders with no items, zero partial item amounts, and 768 orders with no review. The supplementary product category and geolocation joins had 13 unmatched products with populated categories, 278 unmatched customers and 7 unmatched sellers. Those tables do not feed the KPIs.
- No negative prices or freight and no zero prices. The 383 explicit zero freight charges were retained. No malformed dates, actual deliveries before purchase, or invalid review scores were found. Eight delivered orders lacked an actual date. On-time and late flags are blank when not measurable.
- Of 99,224 raw reviews, 547 orders had multiple review rows, and zero orders had tied latest valid answer timestamps. Review ID alone was repeated. Latest valid review selection preserved a single rating per reviewed order.
- The 112,650 item lines reconciled to **R$13,591,643.70** in all-status item value and **R$2,251,909.54** in freight across detail, order and seller-order grains. Rounding delta and order-level seller reconciliation differences were zero.
- The 1,278 multi-seller orders each remained a single row in Orders. SellerOrders had 100,010 order-seller rows covering 98,666 orders with items. Both CSVs were imported into temporary staging and had zero duplicate keys, missing records or unexpected records when compared with their SQLite exports.

[Source fingerprints](source_integrity.txt) · [Missing values and duplicates](source_profile.txt) · [SQL quality checks](quality.txt) · [CSV round-trip](export_validation.txt)

## Acceptance at the Phase 1 stop

| Criterion | Status |
|---|---|
| A1 SQL reproducibility and source profiling | Pass |
| A2 Excel workbook | Pending Phase 2 |
| A3 Tableau workbook and publishing | Pending Phase 3 |
| A4 Cross-tool reconciliation | SQL baseline verified. Excel and Tableau comparison pending. |
| A5 Findings and supporting artifacts | Six SQL-backed findings delivered. Dashboard screenshots pending. |
| A6 Dashboard filter behavior | Pending Tableau implementation and interactive verification |
| A7 Data integrity | Pass for SQL and analytical CSVs |
| A8 Public accessibility | Pending publishing and signed-out verification |
| A9 Owner competency | Pending owner practice and verification |

Next gate is owner review of the two grains, the item and review joins, and a KPI denominator. The exact Kaggle release number remains unverified because the local snapshot has no upstream version manifest. No publication has taken place.
