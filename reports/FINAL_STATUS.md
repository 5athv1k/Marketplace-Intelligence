# Portfolio release status

| Gate | Evidence and remaining checks |
|---|---|
| A1 SQL reproducibility | Passed source profiling, SQLite build and export reconciliation. |
| A2 Excel workbook | Owner confirmed workbook open without repair, KPI and chart display, and interactive PivotTable field manipulation. Desktop Excel for Mac full recalculation and PivotTable source refresh remain pending. |
| A3 Tableau | Marketplace Overview is published, with five KPI cards and four charts. The public image export is reachable. The two additional PRD dashboards are outside the verified public release. |
| A4 Cross-tool reconciliation | Saved Excel formula results matched SQLite for eight headline metrics at reported precision. The public preview displays matching values for the five KPI cards at displayed precision and both review averages. Exact unrounded Tableau reconciliation and date/state scope tests remain pending. |
| A5 Findings | Six evidence-backed findings, qualitative recommendations, and a genuine online Tableau preview are in the release. |
| A6 Filter behavior | Full Tableau filter and action scope checks remain pending. |
| A7 Data integrity | Passed for SQLite and both analytical CSVs. |
| A8 Public accessibility | Public preview retrieved without credentials. Full signed-out interaction and download/extract exposure checks remain pending. The public view is owner-published. The local package contains row-level extracts and remains excluded from Git. |
| A9 Independent owner practice | Exercises are available. The full competency checklist has no recorded pass. |

[Published Tableau dashboard](https://public.tableau.com/app/profile/sathvik.b.r/viz/Tableau_17971816207800/MarketplaceOverview) · [SQL evidence](PHASE_1.md) · [Excel evidence](../excel/EXCEL_VALIDATION.md) · [Tableau build guide](../tableau/BUILD.md)
