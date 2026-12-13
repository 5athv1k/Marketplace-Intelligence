# Excel for the web validation

The workbook was opened in Microsoft Excel for the web. Excel recalculated the formulas on the full imported dataset. The Phase 1 SQLite export checks and benchmark queries are reproducible from [reconciliation.sql](reconcile.sql). The values below were read from the live Excel calculation engine.

| Check | Excel result | SQLite benchmark |
|---|---:|---:|
| Marketplace orders | 99,441 | 99,441 |
| Delivered GMV | R$13,221,498.11 | R$13,221,498.11 |
| Canceled orders | 625 | 625 |
| Measurable delivered orders | 96,470 | 96,470 |
| On-time deliveries | 89,936 | 89,936 |
| On-time rate | 93.22691% | 93.22691% |
| Seller-order rows | 100,010 | 100,010 |
| Median transit days | 10 | 10 |
| Sample standard deviation | 9.555071 | 9.555071 |
| Q1 / Q3 / P90 transit days | 7 / 16 / 23 | 7 / 16 / 23 |
| On-time average / median review | 4.290386 / 5 | 4.290386 / 5 |
| Late average / median review | 2.270491 / 1 | 2.270491 / 1 |

All 23 formulas in Lookups & Checks returned PASS after opening the populated copy. GMV reconciles to the cent. Counts reconcile exactly and the on-time rate is within 0.01 percentage point.

The six PRD tabs are present. Seller analysis uses Analysis!A85:O3182. The web upload created a separate copy because the original blank workbook already used the same name. The workbook uses standard Excel Tables and has no Data Model or Power Pivot dependency. Desktop Excel for Mac remains unavailable in this environment, so desktop compatibility and the desktop reopen and refresh gate require verification on a Mac with Excel installed.

## Saved workbook

- A field-by-field check of the final .xlsx matched 99,441 order rows and 100,010 seller-order rows to the two validated CSVs, including types and blank values. The original nine source files still match their SHA-256 manifest.
- The saved package has four PivotTables with worksheet-based caches and three native chart parts. Stored monthly and seller PivotTable totals matched the benchmarks. The monthly pivot totals 99,441 orders and the seller pivot totals 100,010 seller-orders, each with R$13,221,498.11 delivered GMV.
- The final workbook uses a 20-measurable-order eligibility rule in Analysis!B86. The rank formula reads this input and compares each eligible seller against other eligible sellers.
- The web session timed out during the full-sheet rank update and native PivotTable creation. The final rank formulas, PivotTables and charts were assembled in the local package after the live core calculation check. The final file's interactive refresh, filter and chart redraw remain unverified in Microsoft Excel. The public-sharing settings were never changed.

Open the local copy in Excel for Mac, refresh the PivotTables, and complete the [owner exercises](PHASE_2.md#formula-examples-and-independent-practice) before marking A2 and the Excel portion of A4 complete.
