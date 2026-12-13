# Build Marketplace Intelligence in Excel for Mac

This manual guide targets current Microsoft 365 Excel for Mac. The local workbook (`excel/Marketplace_Intelligence_Release.xlsx`) uses six worksheets with seller performance on Analysis. See [Excel validation](EXCEL_VALIDATION.md) for the completed checks and remaining desktop verification.

## 1. Create the sheets and import data

Create these tabs in order: **README**, **Analysis**, **Seller Performance**, **Pivots & Charts**, **Orders**, **SellerOrders**, **Lookups & Checks**.

1. In each source sheet, select A1. Use **Data → Get Data → Text/CSV** or **Data → From Text (Legacy)**. Import `data/order_summary.csv` into Orders and `data/seller_orders.csv` into SellerOrders. Use UTF-8, comma delimiter and double-quote qualifier. Keep consecutive delimiters separate and retain blank fields. The legacy wizard can set decimal separator to a period under Advanced.
2. Set IDs, state codes, status and `purchase_month` to Text. Use YMD for date columns. Preserve numeric flags, counts, days, ratings and BRL amounts as numbers. Format purchase, actual and estimated dates as `yyyy-mm-dd`. If timestamp columns import as text, preserve them as source metadata. No KPI depends on timestamp arithmetic in Excel.
3. If import produces a table, reuse it. Otherwise select the filled range and use **Insert → Table** with headers. Use table names **tblOrders** (Orders!A1:X99442) and **tblSellerOrders** (SellerOrders!A1:T100011). Disable totals rows. Freeze the header row, apply a lightly banded table style and set currency to `"R$" #,##0.00`.
4. In Orders add the following headers and formulas to the right of the table. Add the two specified columns to SellerOrders too. Confirm the table expands and fills each formula. If needed, use Table Design → Resize Table before filling.

| Cell | Header | Formula in row 2 |
|---|---|---|
| Orders!Y1 | status_label | `=XLOOKUP([@order_status],tblStatus[order_status],tblStatus[status_label],"Unmapped",0)` |
| Orders!Z1 and SellerOrders!U1 | delivered_gmv | `=IF(AND([@order_status]="delivered",ISNUMBER([@item_price])),[@item_price],"")` |
| Orders!AA1 | delivery_group | `=IF([@delivery_measurable]=1,IF([@is_late]=1,"Late","On time"),"Outside measurable cohort")` |
| SellerOrders!V1 | seller_order_key | `=[@order_id]&CHAR(124)&[@seller_id]` |

Create the status mapping in the next step before entering the XLOOKUP. For conditional formatting, highlight Orders S2:S99442 with formula `=NOT(ISNUMBER(S2))`, U2:U99442 with `=NOT(ISNUMBER(U2))`, and O2:O99442 with `=$N2=1`. Use amber for missing data and pale red for late days, with dark text. Adjust the applied ranges after refresh when needed.

## 2. README and mapping

In README put the title in B2. Use B4:C10 for source, reporting period, grain, refresh, currency, interpretation and license. Credit Olist and link to the Kaggle source. The data describes an independent, non-commercial educational portfolio, with no Olist affiliation. Explain that Orders counts marketplace orders and SellerOrders counts orders involving each seller. Several sellers can share the same order. Delivery is attributed at order level and an observed relationship with ratings or seller performance does not establish causation. Document source and reporting limits from the [Phase 1 findings](../reports/PHASE_1.md). Use B12:C30 for metric labels and definitions from the KPI table below. [Olist dataset and CC BY-NC-SA 4.0 license](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

In **Lookups & Checks!A1:B9** create an Excel Table named `tblStatus` from this mapping:

| order_status | status_label |
|---|---|
| approved | Approved |
| canceled | Canceled |
| created | Created |
| delivered | Delivered |
| invoiced | Invoiced |
| processing | Processing |
| shipped | Shipped |
| unavailable | Unavailable |

## 3. KPI formulas

Put KPI labels in Analysis column A and formulas in column B. B2 and B3 are editable first and last inclusive purchase dates. Enter `=DATE(2016,9,4)` and `=DATE(2018,10,17)` for reconciliation. Keep the date window the same when comparing sections or PivotTables. The marketplace KPI block has no order-status filter.

| Cell | Label and business definition | Formula |
|---|---|---|
| B5 | All orders | `=SUMIFS(tblOrders[order_count],tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3)` |
| B6 | Delivered orders | `=COUNTIFS(tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3,tblOrders[order_status],"delivered")` |
| B7 | Delivered orders with known item value | `=COUNTIFS(tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3,tblOrders[order_status],"delivered",tblOrders[item_price],"<>")` |
| B8 | Delivered GMV, item price only | `=IF(B7=0,"",SUMIFS(tblOrders[delivered_gmv],tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3))` |
| B9 | Delivered AOV | `=IF(B7=0,"",B8/B7)` |
| B10 | Canceled orders | `=COUNTIFS(tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3,tblOrders[order_status],"canceled")` |
| B11 | Cancellation rate among all orders | `=IF(B5=0,"",B10/B5)` |
| B12 | Unavailable orders, separately | `=COUNTIFS(tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3,tblOrders[order_status],"unavailable")` |
| B13 | Canceled orders with known item value | `=COUNTIFS(tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3,tblOrders[order_status],"canceled",tblOrders[item_price],"<>")` |
| B14 | Observed canceled item value | `=IF(B13=0,"",SUMIFS(tblOrders[item_price],tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3,tblOrders[order_status],"canceled"))` |
| B15 | Canceled value coverage | `=IF(B10=0,"",B13/B10)` |
| B16 | Measurable delivered orders | `=SUMIFS(tblOrders[delivery_measurable],tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3)` |
| B17 | On-time delivered orders | `=SUMIFS(tblOrders[on_time],tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3)` |
| B18 | On-time rate among measurable deliveries | `=IF(B16=0,"",B17/B16)` |
| B19 | Delivery measurement coverage | `=IF(B6=0,"",B16/B6)` |
| B20 | Mean positive late days | `=IF(B16=B17,"",AVERAGEIFS(tblOrders[late_days],tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3,tblOrders[is_late],1))` |
| B21 | Reviewed orders with valid scores | `=COUNTIFS(tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3,tblOrders[review_score],"<>")` |
| B22 | Mean score among valid reviews | `=IF(B21=0,"",AVERAGEIFS(tblOrders[review_score],tblOrders[purchase_date],">="&B2,tblOrders[purchase_date],"<="&B3,tblOrders[review_score],">=1",tblOrders[review_score],"<=5"))` |
| B23 | Delivered item value coverage | `=IF(B6=0,"",B7/B6)` |

Format rows 8, 9 and 14 as BRL. Format 11, 15, 18, 19 and 23 as percentages. Display days and average ratings to two decimals. Blank rates denote zero eligible records.

## 4. Monthly and customer-state analysis

In Analysis!A26:L26 enter: Month, Orders, GMV (BRL), Canceled, Delivered, Measurable, Late, Cancel %, Coverage %, Late %, Cancel Δ pp, Late Δ pp. Enter `=DATE(2016,9,1)` in A27 and `=EDATE(A27,1)` in A28, filled through A52. Format A27:A52 as `mmm yyyy`. Use M26 for Window note.

Use the following in row 27 and fill through row 52.

| Cell | Formula |
|---|---|
| B27 | `=SUMIFS(tblOrders[order_count],tblOrders[purchase_date],">="&MAX($B$2,$A27),tblOrders[purchase_date],"<="&MIN($B$3,EOMONTH($A27,0)))` |
| C27 | `=IF(COUNTIFS(tblOrders[purchase_date],">="&MAX($B$2,$A27),tblOrders[purchase_date],"<="&MIN($B$3,EOMONTH($A27,0)),tblOrders[order_status],"delivered",tblOrders[item_price],"<>")=0,"",SUMIFS(tblOrders[delivered_gmv],tblOrders[purchase_date],">="&MAX($B$2,$A27),tblOrders[purchase_date],"<="&MIN($B$3,EOMONTH($A27,0))))` |
| D27 | `=COUNTIFS(tblOrders[purchase_date],">="&MAX($B$2,$A27),tblOrders[purchase_date],"<="&MIN($B$3,EOMONTH($A27,0)),tblOrders[order_status],"canceled")` |
| E27 | Use the D27 formula with `"delivered"` in place of `"canceled"`. |
| F27 | Use the B27 formula with `tblOrders[delivery_measurable]` in place of `tblOrders[order_count]`. |
| G27 | Use the B27 formula with `tblOrders[is_late]` in place of `tblOrders[order_count]`. |
| H27 | `=IF(B27=0,"",D27/B27)` |
| I27 | `=IF(E27=0,"",F27/E27)` |
| J27 | `=IF(F27=0,"",G27/F27)` |
| K27 | `=IF(B27<20,"",100*(H27-$B$11))` |
| L27 | `=IF(F27<20,"",100*(J27-(1-$B$18)))` |
| M27 | `=IF(OR($A27>$B$3,EOMONTH($A27,0)<$B$2),"Outside selection",IF(OR($A27<$B$2,EOMONTH($A27,0)>$B$3),"Partial month",IF(B27=0,"No observed orders",IF(B27<20,"Sparse",""))))` |

Extend the month list and formula/chart ranges if future refreshes add months. The SQL report omits the unobserved November 2016 entirely. Here it appears as an explicit gap with no orders and blank GMV. Avoid growth comparisons on sparse or partial months.

Copy A26:L26 to A56:L56 and replace Month with State. Use `=SORT(UNIQUE(tblOrders[customer_state]))` in A57. For B57:G57 use the same monthly aggregate formula templates with these exact substitutions, then fill through row 83 for the 27 states.

- Replace each `">="&MAX($B$2,$A27)` with `">="&$B$2`.
- Replace each `"<="&MIN($B$3,EOMONTH($A27,0))` with `"<="&$B$3,tblOrders[customer_state],$A57`.
- Copy H27:L27 to H57:L57 and fill through row 83. Relative cell references will adjust. Format H:J as percentages and K:L as ordinary numbers labeled in points.

## 5. Descriptive statistics and review comparison

Use Analysis!N2 for the section title. Put measure labels in N4:N12. The filtered spill in R5 is a visible list of eligible days. Leave the rest of column R clear.

| Cell | Measure | Formula |
|---|---|---|
| R5 | Calendar days for delivered orders with usable actual and purchase dates | `=FILTER(tblOrders[delivery_days],(tblOrders[purchase_date]>=$B$2)*(tblOrders[purchase_date]<=$B$3)*ISNUMBER(tblOrders[delivery_days]),"")` |
| O4 | Eligible orders | `=COUNT(R5#)` |
| O5 | Mean transit days | `=IF(O4=0,"",AVERAGE(R5#))` |
| O6 | Median transit days | `=IF(O4=0,"",MEDIAN(R5#))` |
| O7 | Sample standard deviation | `=IF(O4<2,"",STDEV.S(R5#))` |
| O8 | Q1 | `=IF(O4=0,"",QUARTILE.INC(R5#,1))` |
| O9 | Q3 | `=IF(O4=0,"",QUARTILE.INC(R5#,3))` |
| O10 | Interquartile range | `=IF(O4=0,"",O9-O8)` |
| O11 | P90 | `=IF(O4=0,"",PERCENTILE.INC(R5#,0.9))` |
| O12 | Upper IQR fence | `=IF(O4=0,"",O9+1.5*O10)` |

Enter Group, Measurable, Reviewed and Mean review in N15:Q15. Enter Median review in S15. Column R is dedicated to the spill. Enter On time and Late in N16:N17. Fill the formulas from row 16 to 17.

- O16 `=COUNTIFS(tblOrders[purchase_date],">="&$B$2,tblOrders[purchase_date],"<="&$B$3,tblOrders[delivery_group],$N16)`
- P16 `=COUNTIFS(tblOrders[purchase_date],">="&$B$2,tblOrders[purchase_date],"<="&$B$3,tblOrders[delivery_group],$N16,tblOrders[review_score],"<>")`
- Q16 `=IF(P16=0,"",AVERAGEIFS(tblOrders[review_score],tblOrders[purchase_date],">="&$B$2,tblOrders[purchase_date],"<="&$B$3,tblOrders[delivery_group],$N16,tblOrders[review_score],">=1"))`
- S16 `=IF(P16=0,"",MEDIAN(FILTER(tblOrders[review_score],(tblOrders[purchase_date]>=$B$2)*(tblOrders[purchase_date]<=$B$3)*(tblOrders[delivery_group]=$N16)*ISNUMBER(tblOrders[review_score]),"")))`

## 6. Seller performance

Put a minimum measurable delivery count of 20 in Seller Performance!B2. Enter these headers in A4:L4: Seller ID, State, Seller orders, Delivered GMV (BRL), Canceled, Cancel %, Delivered, Measurable, Late, Late %, Mean late days, Late rate rank.

Enter `=SORT(UNIQUE(tblSellerOrders[seller_id]))` in A5 and keep column A clear below it. Enter the following formulas in row 5 and fill B5:L3099. Extend that range if the seller spill grows. Combined totals across sellers measure seller participation and may include an order more than once.

| Cell | Formula |
|---|---|
| B5 | `=XLOOKUP($A5,tblSellerOrders[seller_id],tblSellerOrders[seller_state],"Unmapped",0)` |
| C5 | `=SUMIFS(tblSellerOrders[order_count],tblSellerOrders[seller_id],$A5,tblSellerOrders[purchase_date],">="&Analysis!$B$2,tblSellerOrders[purchase_date],"<="&Analysis!$B$3)` |
| D5 | `=IF(COUNTIFS(tblSellerOrders[seller_id],$A5,tblSellerOrders[purchase_date],">="&Analysis!$B$2,tblSellerOrders[purchase_date],"<="&Analysis!$B$3,tblSellerOrders[order_status],"delivered",tblSellerOrders[item_price],"<>")=0,"",SUMIFS(tblSellerOrders[delivered_gmv],tblSellerOrders[seller_id],$A5,tblSellerOrders[purchase_date],">="&Analysis!$B$2,tblSellerOrders[purchase_date],"<="&Analysis!$B$3))` |
| E5 | `=COUNTIFS(tblSellerOrders[seller_id],$A5,tblSellerOrders[purchase_date],">="&Analysis!$B$2,tblSellerOrders[purchase_date],"<="&Analysis!$B$3,tblSellerOrders[order_status],"canceled")` |
| F5 | `=IF(C5=0,"",E5/C5)` |
| G5 | Use the E5 formula with `"delivered"` in place of `"canceled"`. |
| H5 | Use the C5 formula with `tblSellerOrders[delivery_measurable]` in place of `tblSellerOrders[order_count]`. |
| I5 | Use the C5 formula with `tblSellerOrders[is_late]` in place of `tblSellerOrders[order_count]`. |
| J5 | `=IF(H5=0,"",I5/H5)` |
| K5 | `=IF(I5=0,"",AVERAGEIFS(tblSellerOrders[late_days],tblSellerOrders[seller_id],$A5,tblSellerOrders[purchase_date],">="&Analysis!$B$2,tblSellerOrders[purchase_date],"<="&Analysis!$B$3,tblSellerOrders[is_late],1))` |
| L5 | `=IF(OR(H5=0,H5<$B$2),"",1+COUNTIFS($H$5:$H$3099,">="&$B$2,$H$5:$H$3099,">0",$J$5:$J$3099,">"&J5))` |

In N4:O8, add the eligible seller distribution. Enter labels Eligible sellers, Late rate Q1, Late rate median, Late rate Q3 and Late rate IQR in N4:N8. Use formulas in O4:O8:

- O4 `=COUNT(L5:L3099)`
- O5 `=IF(O4=0,"",QUARTILE.INC(FILTER(J5:J3099,ISNUMBER(L5:L3099)),1))`
- O6 `=IF(O4=0,"",MEDIAN(FILTER(J5:J3099,ISNUMBER(L5:L3099))))`
- O7 `=IF(O4=0,"",QUARTILE.INC(FILTER(J5:J3099,ISNUMBER(L5:L3099)),3))`
- O8 `=IF(O4=0,"",O7-O5)`

Format D as BRL, F/J and O5:O8 as percentage and K as decimal days. Filter the sheet by seller state and inspect the rank alongside the measurable count. When extending the seller range, update the fixed references in L and O4:O7.

## 7. Quality and reconciliation

In Lookups & Checks!A12:E12 enter Check, Excel actual, SQLite expected, Tolerance, Result. Put these rows directly below. Store rates as decimal fractions. Use the full purchase window in Analysis B2:B3 so checks compare identical scopes.

| Row | Check | B formula | C expected | D tolerance |
|---:|---|---|---:|---:|
| 13 | Order rows | `=ROWS(tblOrders[order_id])` | 99441 | 0 |
| 14 | Seller-order rows | `=ROWS(tblSellerOrders[seller_id])` | 100010 | 0 |
| 15 | Excess duplicate orders | `=B13-ROWS(UNIQUE(tblOrders[order_id]))` | 0 | 0 |
| 16 | Excess duplicate seller-orders | `=B14-ROWS(UNIQUE(tblSellerOrders[seller_order_key]))` | 0 | 0 |
| 17 | Blank order IDs | `=COUNTBLANK(tblOrders[order_id])` | 0 | 0 |
| 18 | Blank seller-order key components | `=COUNTBLANK(tblSellerOrders[order_id])+COUNTBLANK(tblSellerOrders[seller_id])` | 0 | 0 |
| 19 | Orders without numeric item price | `=B13-COUNT(tblOrders[item_price])` | 775 | 0 |
| 20 | Orders without numeric review score | `=B13-COUNT(tblOrders[review_score])` | 768 | 0 |
| 21 | Orders with unmapped status | `=COUNTIF(tblOrders[status_label],"Unmapped")` | 0 | 0 |
| 22 | All-status item value | `=SUM(tblOrders[item_price])` | 13591643.70 | 0.01 |
| 23 | Item value minus seller item value | `=ROUND(B22-SUM(tblSellerOrders[item_price]),2)` | 0 | 0 |
| 24 | Freight | `=SUM(tblOrders[freight_value])` | 2251909.54 | 0.01 |
| 25 | Freight minus seller freight | `=ROUND(B24-SUM(tblSellerOrders[freight_value]),2)` | 0 | 0 |
| 26 | KPI total orders | `=Analysis!B5` | 99441 | 0 |
| 27 | KPI delivered GMV | `=Analysis!B8` | 13221498.11 | 0.01 |
| 28 | KPI canceled orders | `=Analysis!B10` | 625 | 0 |
| 29 | KPI on-time rate | `=Analysis!B18` | `=89936/96470` | 0.0001 |
| 30 | KPI measurable denominator | `=Analysis!B16` | 96470 | 0 |
| 31 | Flags balancing to measurable | `=SUM(tblOrders[on_time])+SUM(tblOrders[is_late])-SUM(tblOrders[delivery_measurable])` | 0 | 0 |
| 32 | Order purchase dates with numeric type | `=COUNT(tblOrders[purchase_date])` | 99441 | 0 |
| 33 | Seller-order purchase dates with numeric type | `=COUNT(tblSellerOrders[purchase_date])` | 100010 | 0 |
| 34 | Seller-attributed delivered GMV | `=SUM(tblSellerOrders[delivered_gmv])` | 13221498.11 | 0.01 |
| 35 | Invalid actual date flag | `=SUM(tblOrders[invalid_delivery_date])` | 0 | 0 |

Enter `=IFERROR(IF(AND(ISNUMBER(B13),ISNUMBER(C13),ABS(B13-C13)<=D13),"PASS","FAIL"),"FORMULA ERROR")` in E13 and fill through E35. Use conditional formatting to highlight FAIL and FORMULA ERROR. The 0.0001 tolerance for a rate stored as a fraction equals 0.01 percentage point. Use the [reconciliation evidence](reconciliation.txt) as the external comparison.

## 8. Native PivotTables and charts

For each PivotTable select a cell in the named source table, choose **Insert → PivotTable → From Table/Range**, and choose **Existing Worksheet** at the specified anchor on Pivots & Charts. For each value field use Value Field Settings and explicitly choose **Sum** or **Average** as listed. This uses ordinary PivotTables on Mac. [Microsoft Excel PivotTable instructions](https://support.microsoft.com/en-us/excel/create-a-pivottable-to-analyze-worksheet-data)

| Anchor | Source | Rows | Columns | Values | Filters |
|---|---|---|---|---|---|
| A5 | tblOrders | purchase_month | — | SUM order_count, SUM delivered_gmv | customer_state, status_label |
| F5 | tblOrders | customer_state | delivery_group | SUM order_count | purchase_month, status_label |
| L5 | tblOrders | delivery_group | — | AVERAGE review_score, COUNT review_score, SUM order_count | purchase_month, customer_state |
| R5 | tblSellerOrders | seller_id | — | SUM order_count, SUM delivered_gmv, SUM delivery_measurable, SUM is_late | purchase_month, seller_state |

For the review pivot filter delivery_group to On time and Late. Clear the other filters for reconciliation. Use status filters for detail exploration and label those selections. Keep the Analysis cancellation rate on the all-status population. Set blank values in PivotTable Options to display as blank where practical.

- Select the month and delivered GMV results of the A5 pivot and insert a **line chart**. Create an adjacent line chart for month and order count from the same pivot. Exclude grand totals. Place the charts under the short pivots starting around A42 and G42. Show BRL on the GMV axis.
- Insert a **clustered column chart** around A61 using the L5 pivot's delivery group and average review score. Show a 0–5 vertical scale and leave reviewed counts visible in the pivot. Use teal for on-time, muted orange for late.
- If your Mac version supports slicers, insert one on purchase_month for the state or review pivot and test the scope. Otherwise the report filters provide those controls. Keep units in headers and use a consistent dark header style and light banding on data tables.

## 9. Refresh and verify in Excel

1. Refresh each CSV query or reimport into the existing tables with the same names and types. When using legacy import without a refreshable table, replace the data body, resize the table to the new row count, and confirm the calculated columns fill. Update file paths, month/state/seller ranges and SQL benchmark inputs as applicable. Recalculate using **Formulas → Calculation Options → Automatic**, then **Calculate Now**. Refresh the PivotTables after the source tables recalculate.
2. With all date inputs restored to the full window, check B5, B8, B10, B16 and B18 against Lookups & Checks. Confirm every check passes and inspect date, currency and review cells for type errors. Search for visible formula errors including #REF!, #VALUE!, #DIV/0!, #NAME?, #N/A, #NUM!, #SPILL! and #CALC!.
3. Confirm A5 pivot grand totals of 99,441 orders and R$13,221,498.11 GMV and R5 seller totals of 100,010 seller-orders and the same GMV. In the fulfillment pivot, confirm the measurable group totals of 89,936 on-time and 6,534 late. Check the review pivot counts and means against the reconciliation file.
4. Set Analysis dates to 1–31 August 2018. Verify 6,512 orders, 84 cancellations, R$838,576.64 delivered GMV and 393 late of 6,351 measurable deliveries. Filter the monthly order pivot to SP and independently compare its grand totals against the SP figures in the reconciliation file. Restore all filters and the full date scope.
5. Confirm each chart redraws after changing its PivotTable filter. Save the .xlsx, close it, reopen it in Excel and confirm formulas, pivots, charts and totals persist.

## Formula examples and independent practice

| Function and syntax | Why it is here | Practice |
|---|---|---|
| `SUMIFS(sum_range,criteria_range,criterion,...)` | Adds values passing every test. In B5 it adds one per eligible purchase. In B8 it adds delivered merchandise only. | Rebuild August 2018 order count from tblOrders in an empty cell. |
| `COUNTIFS(range,criterion,...)` | Counts qualifying records. B10 applies date and canceled status. B7 applies date, delivered status and a value-presence test. | Build your own canceled count for SP, then divide by all SP orders. |
| `AVERAGEIFS(average_range,criteria_range,criterion,...)` | Averages eligible numeric rows. B20 uses positive delays from late orders, excluding on-time and nonmeasurable ones. | Compare late days for SP and RJ and show the eligible counts. |
| `IF(test,value_if_true,value_if_false)` | Chooses the appropriate result. B18 gives a blank for zero measurable deliveries. | Select a date with no orders and explain why a blank rate differs from 0%. |
| `IFERROR(value,value_if_error)` | E13 displays a visible error status if the reconciliation itself fails. | In a copy of the formula, divide a comparison input by zero and verify FORMULA ERROR appears. |
| `XLOOKUP(value,lookup_array,return_array,if_missing,match_mode)` | Orders Y2 finds an exact status code and returns the display label. | Look up `shipped`, then try an unknown status and inspect the fallback. |
| `MEDIAN(range)` and `STDEV.S(range)` | O6 shows the midpoint, and O7 measures spread with the sample denominator n−1. | Explain why a 10-day median can coexist with a 12.50-day mean. |
| `QUARTILE.INC(range,quartile)` and `PERCENTILE.INC(range,k)` | O8–O9 describe the middle half and O11 shows that 90% of eligible deliveries were at or below about 23 days. | Change 0.9 to 0.95 in a separate cell and explain the result. |
| `FILTER(array,include,if_empty)` and `UNIQUE(array)` | FILTER feeds only eligible delivery-day or review records to statistics. UNIQUE checks keys and populates seller and state lists. | Rebuild one seller or state list without copying values. |
| `COUNTIFS(...,">"&rate)` as a rank | Seller L5 adds one to the count of eligible sellers with a strictly higher late rate. Tied rates share a rank. | Raise the threshold to 50, count who qualifies, then restore 20. |

For the Phase 2 owner gate, independently build the monthly PivotTable and reproduce one KPI. Explain why cancellation uses all eligible purchases while on-time delivery uses measurable delivered orders only.

## Validation status

- CSV-to-SQL comparisons passed for the full period, August 2018, and SP. Seller-attributed delivered GMV also matched exactly. The two delivery-review cohorts and delivery duration statistics matched at the precision shown. [Evidence](reconciliation.txt)
- Re-run the source comparison from the project root with `sqlite3 -batch :memory: < excel/reconcile.sql`. The comparison stages both CSVs in memory and reads the Phase 1 database without modifying it.
- A2 remains **BLOCKED** until Excel for Mac opens, recalculates, and verifies the finished workbook. A4 has a verified SQL and CSV baseline. Excel reconciliation is pending native execution, and A9 remains pending owner practice.
