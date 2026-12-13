# Marketplace Intelligence

**End-to-End E-Commerce Analytics | SQL · Advanced Excel · Tableau**

![SQLite](https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-1E5C77)
![Microsoft Excel](https://img.shields.io/badge/Microsoft_Excel-217346)
![Tableau](https://img.shields.io/badge/Tableau-087F8C)

**[Open the interactive Tableau dashboard](https://public.tableau.com/app/profile/sathvik.b.r/viz/Tableau_17971816207800/MarketplaceOverview)**

A historical operations review of 99,441 Brazilian marketplace orders, designed for managers deciding where to investigate delivery delays, cancellations, and seller risk. The purchase window runs from 4 September 2016 through 17 October 2018.

[Findings](#business-questions-and-findings) · [Recommendations](#business-recommendations) · [Validation](#data-quality-and-validation) · [Reproduce](#reproduce-the-analysis)

## Executive summary

The marketplace recorded **R$13.22M in delivered merchandise value**, with São Paulo contributing **R$5.07M** and leading both GMV and order count. São Paulo also had the most late deliveries, but Rio de Janeiro had a markedly higher late rate, **12.11% versus 4.49%**. That separates two operational questions: where to handle the largest backlog and where to investigate weaker delivery reliability.

Across the marketplace, **93.23%** of measurable deliveries were on time. Ratings averaged **4.29/5** for reviewed on-time orders and **2.27/5** for reviewed late orders. Among sellers with at least 20 measurable deliveries, **221 of 804** fell into the SQL high-volume, high-late-rate group. These patterns support investigation and prioritization. They do not establish why a delivery was late or who was responsible. [Detailed findings and denominators](reports/PHASE_1.md)

## Dashboard preview

[![Published Marketplace Overview showing five KPI cards, monthly GMV, state performance, review scores and seller delivery risk](reports/figures/marketplace-overview.png)](https://public.tableau.com/app/profile/sathvik.b.r/viz/Tableau_17971816207800/MarketplaceOverview)

*Native-size export of the published Tableau view, 1199 × 826 pixels.*

## Key performance indicators

| Metric | Result | Business definition |
|---|---:|---|
| Total orders | 99,441 | Distinct orders placed in the purchase window, across all statuses |
| Delivered GMV | R$13,221,498.11 | Observed merchandise value from delivered orders, excluding freight |
| Average order value | R$137.04 | Delivered GMV divided by 96,478 delivered orders with known item value |
| Cancellation rate | 0.63% | 625 canceled orders divided by all 99,441 orders |
| Canceled orders | 625 | Distinct orders with status `canceled`. The 609 unavailable orders remain separate. |
| On-time delivery rate | 93.23% | 89,936 on-time deliveries divided by 96,470 measurable delivered orders. Actual and estimated delivery are compared by calendar date. |
| Average late days | 10.62 | Mean positive calendar-day delay across 6,534 measurable late deliveries |
| Average review score | 4.09/5 | Mean latest valid review across 98,673 reviewed orders |

GMV represents item prices observed on delivered orders. The dataset does not establish Olist revenue, margin, or profit. [SQLite and Excel reconciliation](excel/reconciliation.txt)

## Business questions and findings

| Business question | Approach and result | Interpretation |
|---|---|---|
| How did performance change over time? | Group purchases by month and compare all-order volume with delivered GMV. November 2017 led on both measures with **7,544 orders** and **R$987,765.37**. | Use November as a historical capacity case. Sparse September and October 2018 observations make the end of the trend unsuitable as evidence of a collapse. |
| Which states contributed the most GMV? | Group delivered item value by customer state. São Paulo led with **R$5,067,633.16** and **41,746 orders**. | São Paulo is the largest observed commercial and operational exposure. Compare state volumes alongside rates. |
| How efficiently were orders delivered? | Compare actual and estimated delivery dates for measurable delivered orders. March 2018 had **1,328 late deliveries out of 7,003**, or **18.96%**. Rio de Janeiro had **1,495** late deliveries at **12.11%**. | Investigate March’s promised dates and route mix and prioritize Rio de Janeiro for a reliability review. |
| How does delivery timing relate to satisfaction? | Compare the latest valid reviews by delivery timing. The on-time group averaged **4.29/5** across 89,443 reviews. The late group averaged **2.27/5** across 6,381 reviews. Medians were **5** and **1**, respectively. | Late delivery and lower ratings are associated. Product mix, geography, and review participation can also influence the comparison. |
| Which sellers show elevated delivery risk? | Rank sellers by late rate after requiring **20 measurable deliveries**. The SQL screen identified **221 of 804** eligible sellers at or above both the median seller order volume (**54**) and median late rate (**5.26%**). | Focus the first review on sellers with both volume and high late rates. The delivery outcome applies at order level and can be shared by multiple sellers. |
| What cancellation patterns are visible? | Count cancellations by purchase month and customer state. August 2018 led in count with **84 of 6,512 orders (1.29%)**. São Paulo contributed **327 of 625** cancellations across the full window. | Review the August timing and São Paulo concentration as separate signals. Neither identifies a root cause by itself. |

The preview shows the monthly, regional, review, and seller views. The cancellation breakdown and seller investigation screen are reproducible in SQL. [Analytical outputs](reports/analysis.txt) · [Seller ranking query](sql/05_seller_analysis.sql)

## Business recommendations

| Problem | Supporting evidence | Action | Priority | Expected qualitative outcome |
|---|---|---|---|---|
| Late delivery concentration | Rio de Janeiro’s late rate was 12.11%, versus 4.49% in São Paulo. São Paulo still had 1,820 late orders. | Review promised dates and fulfillment routes in Rio de Janeiro. Track São Paulo’s late volume as a separate capacity measure. | High | Separates reliability problems from the effect of operating at higher volume. |
| Lower reviews among late orders | Average reviewed scores were 2.27 late and 4.29 on time. | Compare complaints within matched time periods and regions before selecting a delivery or communication intervention. | High | Identifies which delivery experiences warrant a closer review. |
| Seller investigation queue | 221 eligible sellers crossed both observed median thresholds. | Triage sellers by volume and late rate, then inspect shared orders and handoffs before deciding who should act. | High | Directs investigation to higher-volume cases and reduces misattribution. |
| Cancellation concentration | August 2018 recorded 84 cancellations. São Paulo contributed 327 over the full window. | Examine August orders and São Paulo orders separately by status, seller, and purchase timing. | Medium | Improves the basis for distinguishing recurring problems from isolated spikes. |

## Interactive Tableau dashboard

**Marketplace Overview** brings the order count, delivered GMV, AOV, cancellation rate and on-time rate into a single view. Its monthly line distinguishes observed sales peaks from sparse coverage. State bars show geographic GMV concentration. Review bars compare on-time and late groups. The seller scatter places measurable delivery volume against late rate, with one mark per eligible seller.

The public release is this single dashboard. Separate dashboards, cross-dashboard filter actions and a Tableau intervention matrix are outside the verified public implementation. [Published view](https://public.tableau.com/app/profile/sathvik.b.r/viz/Tableau_17971816207800/MarketplaceOverview)

## Advanced Excel analysis

The local release workbook includes structured Orders and SellerOrders tables, formula-driven KPIs, SQL comparison checks, monthly and regional analyses, a seller selector, descriptive statistics, conditional formatting, four native PivotTables and charts. PivotTable report-filter fields support purchase month, state and status where applicable. The owner confirmed that the workbook opens without repair notices, shows the expected KPIs and charts, and supports PivotTable field manipulation.

Excel uses functions such as SUMIFS, COUNTIFS, AVERAGEIFS, XLOOKUP and QUARTILE.INC. Its order and seller-order pivots use `SUM(order_count)` at their own grain. The eight headline values above match the saved release’s formula results to the reported precision. The workbook stays local because it embeds the analytical records. [Excel build steps](excel/PHASE_2.md) · [Excel validation evidence](excel/EXCEL_VALIDATION.md)

## SQL and data architecture

```mermaid
flowchart LR
    A["Nine Olist source CSVs"] --> B["SQLite raw staging"]
    B --> C["Profile source keys, types and coverage"]
    B --> D["Aggregate item amounts in centavos"]
    B --> E["Select latest valid review per order"]
    D --> F["Orders: one row per order"]
    E --> F
    D --> G["SellerOrders: one row per order and seller"]
    B --> F
    B --> G
    F --> H["Reconciled analytical exports"]
    G --> H
    H --> I["Excel KPIs and PivotTables"]
    H --> J["Tableau Marketplace Overview"]
```

The orders, customers, items, reviews and sellers staging tables drive the model. The remaining source tables support profiling and relationship checks. Items are grouped before order joins, and `ROW_NUMBER` selects one valid review per order using the latest answer timestamp and a deterministic tie rule. LEFT JOINs preserve orders without matching items or reviews. SQL uses CTEs, conditional aggregation, date validation, window functions and set comparison for export reconciliation.

Order-level metrics use the unique order ID. SellerOrders uses the order–seller key, so one multi-seller order can be counted once for each participant. Summing seller-order counts across sellers would overstate marketplace volume. [SQL model](sql/03_model.sql) · [Data dictionary](data/README.md)

## Data quality and validation

| Check | Result |
|---|---|
| Source keys and relationships | Core analytical keys checked for uniqueness and missing references. No source-side orphans in the core joins. |
| Record and money reconciliation | 112,650 item lines reconciled to the cent across item, order and seller-order layers. Both analytical CSVs matched their SQLite records. |
| Missing data and dates | 775 orders without items and 768 without reviews retain missing values. Eight delivered orders without actual delivery dates were excluded from on-time eligibility. |
| Excel and public Tableau | Core Excel metrics reconciled to SQLite. The public preview independently displays the five headline card figures at dashboard precision and the two review averages. |
| Pending | Desktop Excel for Mac full recalculation and PivotTable refresh. End-to-end Tableau filter and refresh testing, exact unrounded Tableau reconciliation, and public download/extract exposure review. |

[Quality checks](reports/quality.txt) · [Export verification](reports/export_validation.txt) · [Acceptance status](reports/FINAL_STATUS.md)

## Repository structure

```text
.
├── README.md
├── Marketplace_Intelligence.md
├── data/       Data dictionary and source checksums
├── excel/      Build instructions, reconciliation SQL and evidence
├── reports/    Aggregate findings, validation reports and Tableau preview
├── sql/        Import, modeling, quality and analysis scripts
└── tableau/    Tableau model and implementation guide
```

Raw CSVs, generated data, workbooks and extracts remain outside the public Git tree. The [project brief](Marketplace_Intelligence.md) records the intended scope. The acceptance status records what the release implements.

## Reproduce the analysis

1. Download the nine CSV files from [Olist on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and extract them into `archive-2/` at the repository root. Run `shasum -a 256 -c data/source-sha256.txt` to compare with the project snapshot.
2. With a fresh database filename, run the following in the repository root. Full statistics use a SQLite build with `median`, `percentile_cont`, and `sqrt` enabled. [Complete SQL run and verification commands](sql/README.md)

   ```sh
   sqlite3 -batch data/marketplace.sqlite < sql/00_run.sql
   sqlite3 -batch -bail -box data/marketplace.sqlite < sql/05_analysis.sql
   sqlite3 -batch data/marketplace.sqlite < sql/06_export.sql
   sqlite3 -batch -box data/marketplace.sqlite < sql/07_verify_exports.sql
   ```

3. Import the two locally generated CSVs into Excel for Mac using the [Excel build guide](excel/PHASE_2.md). Compare the recalculated measures with the [reconciliation evidence](excel/reconciliation.txt).
4. Open [Marketplace Overview](https://public.tableau.com/app/profile/sathvik.b.r/viz/Tableau_17971816207800/MarketplaceOverview). For design and reproduction details, see the [Tableau build guide](tableau/BUILD.md), which also covers proposed views beyond the published release.

## Limitations

The dataset describes historical purchases and does not represent current operations. September and October 2018 have sparse observations and no delivered GMV. Product costs and profit data are absent. Associations between delivery, reviews and seller measures are observational. The minimum seller volume rule reduces small-sample comparisons but excludes smaller sellers from the risk view. Order-level delivery outcomes cannot establish individual seller fault. [Coverage and acceptance notes](reports/FINAL_STATUS.md)

## Dataset and attribution

Data by **Olist**, *Brazilian E-Commerce Public Dataset*, distributed on Kaggle under **CC BY-NC-SA 4.0**. The public repository includes aggregate evidence and a dashboard preview. The original data and row-level extracts are excluded. The dataset license applies to the dataset and relevant data adaptations. No separate project code license is declared. [Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) · [License](https://creativecommons.org/licenses/by-nc-sa/4.0/)

## Author

**Sathvik B R** · [GitHub](https://github.com/5athv1k)

Independent educational data analytics portfolio project with no affiliation to Olist.
