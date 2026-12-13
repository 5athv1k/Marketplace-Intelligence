# MARKETPLACE INTELLIGENCE — BI-ONLY PRD, VERSION 2.2 (FINAL — FROZEN SCOPE)
**Sathvik B R • Portfolio implementation specification**

---

## Marketplace Intelligence
**E-commerce business intelligence & operational analytics**

Owner: Sathvik B R | December 2026 | Implementation brief for Codex

**Purpose:** Fill the Data Analyst resume gaps with demonstrable Excel, Advanced Excel, SQL and native Tableau Public skills. Build a trustworthy historical business case study, not an AI application or a software engineering capstone.

> **v2.2 change note — SCOPE IS NOW FROZEN.** This version folds in nine corrections identified during review of v2.1: Codex/Tableau automation limits, macOS Excel PivotTable compatibility, a filter scope matrix, stronger data quality checks, expanded descriptive statistics, a seller intervention matrix, explicit license documentation, four new acceptance criteria (A6–A9), and cited source documentation. No further PRD revisions are planned. The next step after this document is implementation, not another draft. Scope supersedes PRD v1.0, v2.0 and v2.1; any conflicting prior requirement is obsolete.

---

### 01 / Product and audience

A marketplace operations manager needs to understand sales activity, cancellations, delivery reliability, customer ratings and seller performance. A recruiter needs to inspect the findings and the underlying analysis quickly. Use real anonymized Olist records; do not imply affiliation with Olist or access to a live business.

**Core scope and delivery priorities**

| Priority | Deliverable |
|---|---|
| Required | Real dataset + SQL scripts + validated analytical CSV exports. |
| Required | Native Excel workbook with inspectable formulas, lookups, PivotTables and quality checks, compatible with Excel for Mac (see Section 04). |
| Required | Native Tableau Public workbook (.twbx) with calculated fields, data relationships and interactive dashboards, published to the owner's Tableau Public profile. |
| Required | Business findings, evidence, limitations and GitHub repository. |
| Optional | Simple GitHub Pages portfolio page linking to the published Tableau Public dashboard. Neither replaces the native workbook. |

**Strict exclusions**

No Python, pandas, Jupyter, Plotly, ML, XGBoost, Docker, cloud database, API, backend, CI/CD, React, SaaS architecture or Power BI/DAX. No second marketing dataset in this release. Use descriptive statistics only (expanded scope in Section 04a). No fabricated numbers or placeholder files presented as completed work.

---

### 02 / Data & SQL requirements

Use one real dataset and a simple local SQL engine. Reproducible calculations matter more than infrastructure.

**Source and grain**

Olist Brazilian E-Commerce Public Dataset (Kaggle): approximately 100,000 historical orders from 2016–2018. Download the original files, check actual row counts and date ranges, and record the dataset version, source and license (see Section 06a). Use BRL (R$), not INR. Consider storing currency as integer centavos internally in SQLite for exact monetary reconciliation, converting to decimal only for display.

| Source CSV (Olist filenames abbreviated) | Grain / purpose |
|---|---|
| orders_dataset | One row per order_id; status, purchase and delivery timestamps. |
| order_items_dataset | One row per order_id + order_item_id; price, freight and seller_id. |
| customers_dataset | One row per customer_id; use customer_unique_id for repeat behavior; state for geography. |
| order_reviews_dataset | Review records; may contain multiple records per order. |
| sellers_dataset | One row per seller_id; seller geography. |

**SQL implementation (SQLite default)**

- Use SQLite locally on macOS via `sqlite3` or a GUI; no server installation. PostgreSQL or MySQL are acceptable if already available, but do not add Docker. Document the chosen dialect and exact import/run/export commands.
- Import CSVs into staging tables; inspect keys, duplicate rows, missing values, malformed dates and unmatched joins. Preserve raw files; document fixes and exclusions rather than silently dropping records.
- Aggregate items to order grain before joining to orders. Choose one valid review per order using latest `review_answer_timestamp`, with a documented deterministic tie rule. Never join unaggregated items and reviews directly.
- Create `order_summary` (one row per order) and `seller_orders` (one row per order_id + seller_id), with item/freight sums, order status and delivery flags. Preserve missing item/review data as null; do not label it zero without justification.
- Add a numeric `order_count` column (value = 1) to both exports at their native grain. This lets Excel PivotTables compute counts with ordinary SUM aggregation instead of Distinct Count, which is unavailable without the Data Model on Excel for Mac (see Section 04).
- Export `order_summary.csv` and `seller_orders.csv`. Include SQL examples for JOIN, GROUP BY, CASE, CTE, subquery and at least one window function (seller ranking or monthly comparison).

**Data quality checks (expanded)**

In addition to key uniqueness and join-coverage checks, explicitly check for and document:

- Negative or zero prices and freight charges.
- Orders with missing or partially missing item values.
- Delivery dates earlier than purchase dates (logically invalid).
- Review scores outside the valid 1–5 range.
- Orders with no matching items or no matching reviews.
- Multi-seller orders, to confirm they are not double-counted at order grain.
- Rounding discrepancies between item-level sums and order-level totals.

**Data acceptance:** Verify unique output keys, report unmatched records, compare source item totals to aggregated item totals, and confirm joins do not inflate order counts or monetary amounts.

---

### 03 / KPI contract

Use identical filters, formulas, denominators and date basis in SQL, Excel and Tableau. Order date means purchase date. Keep full precision internally; display currency to two decimals.

| Metric | Definition / interpretation |
|---|---|
| Total orders | Distinct order_id across all statuses in the selected purchase period. |
| Delivered GMV (R$) | Sum item price for delivered orders only. Exclude freight; this is observed merchandise value, not Olist revenue or profit. |
| Average order value | Delivered GMV / delivered orders with known item value. Report coverage and exclude unknown item values from denominator. |
| Cancellation rate | Canceled orders / all orders. Count status canceled only; report unavailable separately. Use all orders in the selected period. |
| Canceled order value | Sum known item prices for canceled orders. Report count/coverage of canceled orders with item data; not confirmed financial loss. |
| On-time delivery rate | Delivered orders with both actual and estimated dates and actual calendar date on/before estimate / delivered orders with both dates. |
| Average late days | Mean positive calendar-day delay among late measurable delivered orders. Show measurable coverage; compare seller groups using count. |
| Average review score | Mean valid 1–5 score from the chosen review per order. Show reviewed order count; exclude missing/invalid scores. |
| Seller order count / GMV | Distinct orders involving each seller; seller-attributed delivered item price. Multi-seller orders count once per seller; do not sum seller counts as marketplace order count. |

**Business questions and analysis**

- Which months and customer states account for the largest delivered GMV and order volume? Flag partial months; avoid misleading growth comparisons.
- Where are cancellations and late deliveries concentrated? Compare order volume, cancellation rate, delay rate and coverage; avoid ranking tiny groups without a minimum count.
- How do average and median review scores differ between on-time and late delivered orders? Describe association, not causation.
- Which sellers combine meaningful order volume with poor delivery performance? Attribute delivery at order level, not proof of seller fault.

Optional if time permits: repeat-customer rate within observed data, with customer_unique_id and a stated observation window. No predictive claims.

---

### 04 / Excel & Advanced Excel

The workbook is a primary portfolio artifact. It must be a genuine .xlsx with working formulas and actual PivotTables, not a static CSV or a screenshot of a workbook.

**macOS compatibility requirement:** Excel for Mac does not support the Data Model, and PivotTable Distinct Count depends on the Data Model. Do not rely on Distinct Count. Use the `order_count` column from Section 02 and ordinary SUM-based PivotTable aggregation instead — this produces correct counts at each table's native grain without requiring Power Pivot or any Windows-only feature.

| Worksheet | Required contents |
|---|---|
| README | Source, refresh instructions, workbook grain, KPI definitions, coverage notes and limitations. |
| Orders | Import order_summary.csv as an Excel Table. Keep dates numeric/date typed and monetary columns numeric; preserve IDs as text. |
| SellerOrders | Import seller_orders.csv as a separate table; document why it has a different grain. |
| Lookups & Checks | Status mapping table; formulas for missing values, distinct-key/row-count checks and reconciled totals. |
| Analysis | Formula-driven KPI cells, monthly/region summaries, descriptive statistics (see 04a) and comparisons. |
| Pivots & Charts | Native PivotTables using SUM(order_count) for counts, date/status or state filters, monthly GMV/order chart and delivery/review comparison. |

**Minimum demonstrable skills**

- Basic Excel: tables, sorting/filtering, correct data types, date formatting, charts and conditional formatting for missing/late records.
- Advanced Excel: SUMIFS, COUNTIFS, AVERAGEIFS, IF/IFERROR and XLOOKUP (or INDEX/MATCH). Use real business tasks; do not add unused formulas merely for keywords.
- PivotTables: monthly delivered GMV and order counts (via SUM(order_count)); delivery status by state; seller order counts/GMV using SellerOrders. Use slicers if supported; verify totals against SQL.
- Statistics: see Section 04a below.

#### 04a / Descriptive statistics (expanded)

Beyond basic averages and rates, compute the following using Excel formulas and/or SQL — all remain descriptive statistics, no ML or external libraries involved:

| Method | Business application |
|---|---|
| Mean | Average delivery delay |
| Median | Typical delivery time (robust to outliers) |
| Standard deviation | Delivery time variability |
| Quartiles (Q1/Q3) | Seller performance distribution |
| Interquartile range (IQR) | Identify unusually long deliveries |
| 90th percentile | Understand the worst delivery experiences |
| Percentage-point difference | Compare cancellation and late-delivery rates across segments |

Use Excel's `AVERAGE`, `MEDIAN`, `STDEV.S`, `QUARTILE.INC` and `PERCENTILE.INC` functions, or equivalent SQL window/aggregate functions. Document the denominator and eligible-record filter for each statistic in plain language, consistent with the KPI contract's discipline.

**Excel completion gate**

Open the workbook in Microsoft Excel and recalculate. Inspect formulas, refresh tables/pivots, test filters and verify selected KPI totals against SQL. No #REF!, #VALUE!, #DIV/0! or broken links in final report cells. Use Excel on Mac for this phase; feature availability varies by version.

**Codex boundary:** If native Excel authoring is unavailable, deliver the SQL exports, formula specification and step-by-step workbook build instructions. Mark the workbook/PivotTables as BLOCKED until the owner creates and validates them in Excel. Do not use Python to manufacture the workbook or claim a CSV is a completed workbook.

---

### 05 / Native Tableau Public report

Build the dashboard in Tableau Public Desktop, installed and run locally on macOS. This is the main presentation deliverable, not a handoff-only substitute.

**Codex automation boundary (critical):** Tableau Public running natively on macOS solves the *operating system* problem, but it does not by itself give Codex the ability to operate Tableau's graphical interface. Codex has high feasibility for writing SQL, validating CSV data, drafting calculated-field formulas and producing worksheet/dashboard build specifications. Codex has **unverified or likely-unavailable** feasibility for directly creating a native `.twbx` workbook, performing drag-and-drop visual construction, interactively verifying dashboard behavior, or publishing to the owner's Tableau Public account (which requires account access and authorization Codex does not have). Codex must state plainly which of these it can and cannot do before claiming progress, and must mark the workbook **BLOCKED** until the owner has actually built it in Tableau Desktop, verified its interactions, and published it. A generated specification document is not a substitute for a working workbook.

**Data model and setup**

- Connect Tableau Public directly to the two SQL exports: `order_summary.csv` and `seller_orders.csv`. Document exact file paths and refresh steps so the workbook can be rebuilt on another machine.
- Model: Orders and SellerOrders joined via a **relationship** (not a blend) on order_id, preserving each table's native grain — Orders stays one row per order; SellerOrders stays one row per order_id + seller_id. Do not flatten these into a single denormalized table, which would double-count order-level metrics on multi-seller orders. Set relationship cardinality and referential integrity options explicitly rather than leaving Tableau's defaults unexamined — incorrect settings can silently exclude unmatched records or inflate totals.
- Build a **date hierarchy** from purchase date (Year → Quarter → Month) using Tableau's native date fields for trend drill-down. No separate date dimension table is required.
- Create explicit **calculated fields** for each required KPI, using COUNTD for distinct counts and safe division patterns (e.g., `IF [Denominator] = 0 THEN NULL ELSE [Numerator] / [Denominator] END`) to avoid divide-by-zero errors. Example definitions:
  - `Total Orders` = `COUNTD([Order Id])`
  - `Delivered GMV` = `SUM(IF [Order Status] = "delivered" THEN [Item Price] END)`
  - `Cancellation Rate` = `COUNTD(IF [Order Status] = "canceled" THEN [Order Id] END) / COUNTD([Order Id])`
  - `On-Time Rate` = distinct count of delivered orders meeting the on-time definition from Section 03, divided by distinct count of eligible delivered orders with both date fields present
- Calculate filtered denominators from eligible records only, matching the KPI contract in Section 03 exactly — never average pre-computed subgroup percentages.

**Filter scope matrix (required)**

Selecting an order-status filter (e.g., "Canceled only") must not silently corrupt the denominator of a rate that is defined across all statuses. For example, filtering to canceled orders only and then displaying "cancellation rate" would wrongly show a number near 100%, instead of the true marketplace-wide rate. To prevent this, document and implement the following scope rules before building dashboards:

| Filter | Affects | Does NOT affect |
|---|---|---|
| Purchase date range | All KPI cards and all detail charts | — |
| Customer state | All KPI cards and all detail charts | — |
| Order status | Detail charts that are inherently status-specific (e.g., late-delivery breakdown, which is delivered-only by definition) | Marketplace-wide KPI cards whose own denominator already spans all statuses (e.g., Total Orders, Cancellation Rate) — these must compute from the full eligible population regardless of the status filter's selection, or the status filter must be scoped only to the charts where it is semantically valid |
| Seller selection | Seller Performance dashboard only | Marketplace Overview and Fulfillment dashboards, unless the interaction is explicitly intended and clearly labeled |

Implement this using Tableau's filter actions (not global quick filters applied blindly to every sheet) and context filters where appropriate. Label on each dashboard which filters are in scope for that view.

| Dashboard | Required visuals and interactions |
|---|---|
| 01 / Marketplace overview | KPI cards for total orders, delivered GMV, AOV, cancellation rate; monthly trend line; customer state comparison (map or bar). Purchase date and state filters apply per the scope matrix above. |
| 02 / Fulfillment & experience | On-time rate and late days; late delivery by state/month; review score comparison by delivery status; measurable and reviewed order counts; date and state filters. |
| 03 / Seller performance & intervention | Seller order volume, attributed delivered GMV, cancellation and late rates with denominators; a **seller intervention matrix** (below); seller and date filters; minimum volume threshold (default 20 measurable delivered seller-orders for late-rate ranking). |

**Seller intervention matrix (differentiation feature)**

On the Seller Performance dashboard, add a scatter plot of order volume (x-axis) against late-delivery rate (y-axis), using reference lines (e.g., median volume, median late rate) or a parameter-driven threshold to divide sellers into four quadrants:

| Seller category | Recommended action |
|---|---|
| High volume + high late rate | Prioritize operational investigation |
| Low volume + high late rate | Monitor and review |
| High volume + low late rate | Identify successful practices |
| Low volume + low late rate | Routine monitoring |

Use the existing minimum threshold of 20 measurable seller-orders before a seller is eligible for late-rate ranking. Clearly explain threshold selection in a tooltip or caption, and explicitly state that this shows statistical association between volume and delay, not proof of seller fault — consistent with the business-question framing in Section 03. This turns the dashboard from a set of charts into a decision-support view without adding any new technology to the stack.

**Design and usability**

Use a restrained, consistent business-report style; clear chart titles, BRL formatting, readable labels, legends, tooltips and accessible contrast. Display the period, data source, exclusions and sample counts on each dashboard. No fabricated demo values.

**Publishing**

Publish the finished workbook (.twbx) to the owner's Tableau Public profile directly from the desktop app. This produces a public, shareable URL a recruiter can open without installing software or logging in. Keep a local copy of the .twbx file in the repository's `tableau/` folder in addition to the published link. Before publishing, review what the published extract will expose (see Section 06a) — Tableau Public workbooks and their underlying data are generally accessible to anyone with the link, and the packaged workbook can contain the data itself.

---

### 06 / Delivery, deployment & validation

Make the project easy to inspect and easy to reproduce. No extra engineering stack is required.

| Path / artifact | Content |
|---|---|
| README.md | Business question, source, actual findings, screenshots, run/refresh instructions, limitations, license attribution and links. |
| sql/ | Import instructions, quality checks, analytical tables/views, business queries and reconciliation. |
| data/ | Data dictionary, source link, license note (see 06a) and permitted exports; keep restricted raw data out of the repo. |
| excel/ | Validated workbook (.xlsx), or clearly labeled build instructions if blocked. |
| tableau/ | Validated workbook (.twbx), calculated field definitions, filter scope matrix, data model notes, published dashboard link and build checklist. |
| reports/ | Dashboard screenshots, concise executive findings and KPI reconciliation results. |
| docs/ (optional) | Static GitHub Pages landing page with screenshots, findings and a link to the published Tableau Public dashboard. No custom interactive dashboard of its own. |

#### 06a / Dataset license and attribution (required)

The Olist Brazilian E-Commerce Public Dataset is distributed under **CC BY-NC-SA 4.0** (Attribution–NonCommercial–ShareAlike). Before publishing any artifact derived from it:

- Include clear attribution to Olist and a link to the original Kaggle dataset page in the README and on the published Tableau dashboard.
- State explicitly that this is a non-commercial educational/portfolio project, not an Olist product and not affiliated with Olist.
- Understand that ShareAlike terms apply to adaptations of the data itself — review what the Tableau Public extract will expose before publishing, since it may contain a copy of the underlying data.
- Do not imply the project reflects a live business or current Olist operations.

**Acceptance checklist**

- **A1:** SQL runs on the chosen local engine; keys, row counts, missing data, and join totals are documented.
- **A2:** Workbook is opened and recalculated in Excel; formulas and native PivotTables function using SUM(order_count), without relying on Distinct Count or the Data Model.
- **A3:** Tableau workbook opens, refreshes and filters correctly in Tableau Public Desktop; data relationships and calculated fields are inspected and published successfully to the owner's Tableau Public profile.
- **A4:** Reconcile at least total orders, delivered GMV, canceled order count and measurable on-time rate across all three tools for the same date scope. Counts exact; currency within R$0.01; rates within 0.01 percentage point.
- **A5:** At least five evidence-backed findings with metrics, context, recommended actions and limitations. Links and screenshots reflect actual completed work.
- **A6 — Filter validation:** Test date, state and seller/status filters against the filter scope matrix (Section 05) to confirm no filter combination silently produces a misleading KPI denominator.
- **A7 — Data integrity:** Verify multi-seller orders are not double-counted, missing reviews and invalid dates are handled per the documented rules, and monetary totals reconcile to the precision stated in Section 03.
- **A8 — Public accessibility:** Verify the published Tableau dashboard loads correctly from a signed-out browser, and confirm what the public can see or download from the published extract.
- **A9 — Owner competency:** The owner can independently write a SQL join used in this project, build an Excel PivotTable from the exports, and modify a Tableau calculated field, without AI assistance, and can explain the reasoning behind at least one KPI's denominator.

Do not declare the project complete unless A1–A9 pass. If a native tool is unavailable, state the blocker and the remaining manual step; publish only honestly labeled work.

---

### 07 / Codex execution brief

Follow the requirements in sequence. The owner is learning the tools; preserve inspectability and explain why the calculations work.

| Phase | Implementation and exit condition |
|---|---|
| 1 / Dataset & SQL | Inspect the actual CSVs, verify source keys, build local SQL staging, export analytical tables (including the `order_count` column) and run the expanded quality checks (Section 02). Owner reviews data grain and joins. |
| 2 / Excel | Create or guide native workbook, formulas, descriptive statistics (04a) and PivotTables using SUM(order_count). Owner opens Excel, recalculates and verifies one KPI independently. |
| 3 / Tableau Public | State explicitly which parts of workbook creation Codex can perform versus which require the owner's manual GUI work (Section 05 automation boundary). Provide calculated field definitions, the filter scope matrix, and the seller intervention matrix specification. Owner builds the workbook in Tableau Public Desktop on macOS, verifies calculated fields and filter behavior, then publishes to their Tableau Public profile. |
| 4 / Findings & publishing | Reconcile KPI results, document actual insights, prepare README with license attribution (06a), publish artifacts and optional static page. Verify public links from a signed-out browser. |
| 5 / Learning & review | Provide short explanations, practice tasks and a final status list (PASS / FAIL / BLOCKED) with evidence per acceptance criterion A1–A9. |

**Implementation instructions**

- Read this PRD in full. Implement only the BI scope. Do not silently introduce Python, a web app, ML, infrastructure or Power BI to make delivery easier.
- Use actual downloaded data and label results with their denominator, currency and time period. If data is missing, ask for the file or flag the blocker. Never invent analytical findings.
- Work incrementally. Keep original files intact. Do not upload data, publish publicly or change a repository without the owner approving the destination and license checks.
- For every important SQL query, Excel formula and Tableau calculated field, include a beginner-friendly explanation, one example and a short independent practice exercise. The owner should be able to reproduce a query, formula or calculated field without AI — this is tested directly by acceptance criterion A9.
- At handoff provide the file tree, exact commands/refresh steps, acceptance results (A1–A9), blockers and the evidence for each finding. Do not call a handoff guide a finished native workbook.

**Reference links**

- Olist Brazilian E-Commerce Public Dataset (Kaggle) — primary dataset; verify license terms before sharing: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
- Tableau Public — Get started guide: https://public.tableau.com/en-us/s/resources
- Tableau Public — Publishing and sharing workbooks: https://help.tableau.com/current/pro/desktop/en-us/publish_tableaupublic.htm
- Tableau — Relationships, cardinality and referential integrity: https://help.tableau.com/current/pro/desktop/en-us/datasource_relationships.htm
- Microsoft — PivotTable Distinct Count and Data Model availability on Excel for Mac: https://support.microsoft.com/

**Success:** a recruiter sees real analytical evidence, the owner can independently explain core SQL/Excel/Tableau operations, and no deliverable is overstated. Resume skills should reflect only work the owner can demonstrate.

---

**This scope is frozen as of v2.2.** No further PRD revisions are planned before implementation begins. The next action is Phase 1: SQLite setup and CSV import.
