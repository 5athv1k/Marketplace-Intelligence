# Marketplace Intelligence in Tableau Public

The [owner-published Marketplace Overview](https://public.tableau.com/app/profile/sathvik.b.r/viz/Tableau_17971816207800/MarketplaceOverview) is the portfolio release. This guide documents the broader PRD design, including additional views and filters that remain outside the verified public implementation.

## Connect and relate the inputs

1. Choose **Text File** and open `data/order_summary.csv`. Name the logical table **Orders**.
2. Add a second text-file connection to `data/seller_orders.csv`. Drag it next to Orders on the logical canvas and name it **SellerOrders**. Relate `Orders.order_id = SellerOrders.order_id`. Keep the tables on the logical canvas.
3. Set Orders cardinality to **One**, SellerOrders to **Many** and referential integrity to **Some records match** on both sides. The conservative settings retain orders with no seller rows. SQL verified that 775 orders have no items.
4. In the data pane, rename calculation inputs with the aliases below. Set IDs and states to String, purchase dates to Date, prices to decimal Number, flags and counts to whole Number. Keep source blanks as null. Create a **Purchase Date** date hierarchy with calendar Year → Quarter → Month through Tableau’s native date levels, using the Orders date on marketplace sheets. Use seller purchase date on seller sheets.
5. On rebuild or refresh, replace the CSVs in `data/`, use **Edit Connection** to repoint both files if their locations changed, and refresh the data or regenerate the extract. Verify relationship settings, data types and benchmark totals again.

| Orders source field | Tableau field |
|---|---|
| order_id, order_status, purchase_date, customer_state | Order ID, Order Status, Purchase Date, Customer State |
| item_price, delivery_measurable, on_time, is_late | Order Item Price, Order Measurable, Order On Time, Order Late |
| late_days, review_score | Order Late Days, Review Score |

| SellerOrders source field | Tableau field |
|---|---|
| order_id, seller_id, order_status, purchase_date | Seller Order ID, Seller ID, Seller Order Status, Seller Purchase Date |
| customer_state, seller_state, item_price | Seller Customer State, Seller State, Seller Item Price |
| delivery_measurable, is_late, late_days | Seller Measurable, Seller Late, Seller Late Days |

## Calculated fields

Create each named field with the formula on the right. Keep calculation dependencies in the listed order. Show BRL to two decimals and rates as percentages. No freight enters GMV. The all-status date selection feeds Total Orders and Cancellation Rate.

| Name | Tableau calculation |
|---|---|
| Total Orders | `COUNTD([Order ID])` |
| Delivered Item Value | `IF [Order Status] = "delivered" THEN [Order Item Price] END` |
| Delivered GMV | `SUM([Delivered Item Value])` |
| Delivered Orders | `COUNTD(IF [Order Status] = "delivered" THEN [Order ID] END)` |
| Delivered Orders With Value | `COUNTD(IF NOT ISNULL([Delivered Item Value]) THEN [Order ID] END)` |
| Delivered Value Coverage | `IF [Delivered Orders] > 0 THEN [Delivered Orders With Value] / [Delivered Orders] END` |
| AOV | `IF [Delivered Orders With Value] > 0 THEN [Delivered GMV] / [Delivered Orders With Value] END` |
| Canceled Orders | `COUNTD(IF [Order Status] = "canceled" THEN [Order ID] END)` |
| Cancellation Rate | `IF [Total Orders] > 0 THEN [Canceled Orders] / [Total Orders] END` |
| Unavailable Orders | `COUNTD(IF [Order Status] = "unavailable" THEN [Order ID] END)` |
| Canceled Orders With Value | `COUNTD(IF [Order Status] = "canceled" AND NOT ISNULL([Order Item Price]) THEN [Order ID] END)` |
| Observed Canceled Value | `SUM(IF [Order Status] = "canceled" THEN [Order Item Price] END)` |
| Canceled Value Coverage | `IF [Canceled Orders] > 0 THEN [Canceled Orders With Value] / [Canceled Orders] END` |
| Measurable Deliveries | `COUNTD(IF [Order Status] = "delivered" AND [Order Measurable] = 1 THEN [Order ID] END)` |
| On-time Deliveries | `COUNTD(IF [Order Status] = "delivered" AND [Order Measurable] = 1 AND [Order On Time] = 1 THEN [Order ID] END)` |
| Late Deliveries | `COUNTD(IF [Order Status] = "delivered" AND [Order Measurable] = 1 AND [Order Late] = 1 THEN [Order ID] END)` |
| Delivery Measurement Coverage | `IF [Delivered Orders] > 0 THEN [Measurable Deliveries] / [Delivered Orders] END` |
| On-time Rate | `IF [Measurable Deliveries] > 0 THEN [On-time Deliveries] / [Measurable Deliveries] END` |
| Late Rate | `IF [Measurable Deliveries] > 0 THEN [Late Deliveries] / [Measurable Deliveries] END` |
| Average Late Days | `AVG(IF [Order Status] = "delivered" AND [Order Measurable] = 1 AND [Order Late] = 1 AND [Order Late Days] > 0 THEN [Order Late Days] END)` |
| Delivery Timing | `IF [Order Status] = "delivered" AND [Order Measurable] = 1 THEN IF [Order Late] = 1 THEN "Late" ELSEIF [Order On Time] = 1 THEN "On time" END END` |
| Valid Review Score | `IF [Review Score] >= 1 AND [Review Score] <= 5 THEN [Review Score] END` |
| Reviewed Orders | `COUNTD(IF NOT ISNULL([Valid Review Score]) THEN [Order ID] END)` |
| Average Review | `AVG([Valid Review Score])` |
| Median Review | `MEDIAN([Valid Review Score])` |
| Partial Source Month | `IF DATETRUNC('month',[Purchase Date]) = #2016-09-01# OR DATETRUNC('month',[Purchase Date]) = #2018-10-01# THEN "Partial source month" ELSE "Observed month" END` |
| Seller Orders | `COUNTD([Seller Order ID])` |
| Seller Delivered GMV | `SUM(IF [Seller Order Status] = "delivered" THEN [Seller Item Price] END)` |
| Seller Canceled Orders | `COUNTD(IF [Seller Order Status] = "canceled" THEN [Seller Order ID] END)` |
| Seller Cancellation Rate | `IF [Seller Orders] > 0 THEN [Seller Canceled Orders] / [Seller Orders] END` |
| Seller Delivered Orders | `COUNTD(IF [Seller Order Status] = "delivered" THEN [Seller Order ID] END)` |
| Seller Measurable Orders | `COUNTD(IF [Seller Order Status] = "delivered" AND [Seller Measurable] = 1 THEN [Seller Order ID] END)` |
| Seller Late Orders | `COUNTD(IF [Seller Order Status] = "delivered" AND [Seller Measurable] = 1 AND [Seller Late] = 1 THEN [Seller Order ID] END)` |
| Seller Late Rate | `IF [Seller Measurable Orders] > 0 THEN [Seller Late Orders] / [Seller Measurable Orders] END` |
| Seller Measurement Coverage | `IF [Seller Delivered Orders] > 0 THEN [Seller Measurable Orders] / [Seller Delivered Orders] END` |
| Seller Average Late Days | `AVG(IF [Seller Order Status] = "delivered" AND [Seller Measurable] = 1 AND [Seller Late] = 1 AND [Seller Late Days] > 0 THEN [Seller Late Days] END)` |
| Eligible Seller | `[Seller Measurable Orders] >= [Minimum Measurable Seller Orders]` |
| Seller Late Rank | `RANK([Seller Late Rate], 'desc')` |

Create integer parameter **Minimum Measurable Seller Orders**, default **20**, minimum **1**. Apply Eligible Seller = True to the rank and scatter sheets. Keep the unranked detail table available for smaller sellers with its denominators visible. Compute Seller Late Rank using Seller ID across the full eligible mark set in the rank sheet.

For the scatter, set these table calculations to **Specific Dimensions → Seller ID**. Keep one mark per seller, with seller state in tooltip as an attribute. Use entire-table reference lines on the same two axes, with aggregation **Median**. Medians recompute for eligible sellers in the selected date and customer-state cohort.

```tableau
// Seller Volume Median
WINDOW_MEDIAN([Seller Orders])

// Seller Late Rate Median
WINDOW_MEDIAN([Seller Late Rate])

// Seller Intervention
IF [Seller Orders] >= [Seller Volume Median] THEN
    IF [Seller Late Rate] >= [Seller Late Rate Median] THEN
        "Prioritize operational investigation"
    ELSE
        "Identify successful practices"
    END
ELSE
    IF [Seller Late Rate] >= [Seller Late Rate Median] THEN
        "Monitor and review"
    ELSE
        "Routine monitoring"
    END
END
```

## Build the three dashboards

Use tiled containers, a common header and three navigation buttons. Start at 1280 × 850. Use white panels on a light background, dark navy text, teal for GMV and on-time timing, and muted orange for delays. Use visible labels alongside color. Show purchase period, cohort counts, and a source credit on each dashboard.

| Dashboard | Minimal worksheet build and placement |
|---|---|
| Marketplace Overview | Top row has four Text sheets for Total Orders, Delivered GMV, AOV and Cancellation Rate. Add coverage to the AOV tooltip. Middle row has two line sheets with continuous purchase month on Columns and orders or GMV on Rows. Show partial-month notes and the sparse tail. Bottom uses state on Rows and GMV on Columns as sorted bars, with order count and cancellation rate in tooltip. Include a companion state volume bar or an orders measure toggle. Show canceled count, unavailable count, and observed canceled value and coverage in the cancellation tooltip. |
| Fulfillment & Customer Experience | Top cards have On-time Rate, Average Late Days, Measurable Deliveries and Reviewed Orders. Show coverage and reviewed count as context. Add a monthly late-rate line with late count and denominator. Place a state bottleneck chart below it, with state on Rows, Late Rate on Columns, and late counts and coverage in tooltip. For a ranked bottleneck view, filter states to at least 20 measurable deliveries. Compare average and median reviews by Delivery Timing with a 0–5 axis and reviewed count. Filter the review comparison to the two measurable timing groups. |
| Seller Performance & Intervention | Place the eligible rank table beside the scatter. Rank table fields include Seller ID, Seller Late Rank, Seller Orders, seller GMV, Seller Measurable Orders and Seller Late Rate. Add cancellation count/rate and late days to tooltip. Scatter uses Seller Orders on X, Seller Late Rate on Y, Seller ID on Detail and Seller Intervention on Color. Label both median lines. Include a seller detail sheet with counts, rates, coverage and seller state. State that delivery is attributed at order level and the matrix does not establish seller fault. |

### Filter scope

Use shared parameters **From Purchase Date** and **Through Purchase Date** (Date, default 2016-09-04 and 2018-10-17) and **Customer State Selection** (String, list values All plus actual customer states). Show the controls on all three dashboards. For each sheet apply the corresponding Boolean scope field as True.

```tableau
// Orders Scope
[Purchase Date] >= [From Purchase Date]
AND [Purchase Date] <= [Through Purchase Date]
AND ([Customer State Selection] = "All" OR [Customer State] = [Customer State Selection])

// Seller Scope
[Seller Purchase Date] >= [From Purchase Date]
AND [Seller Purchase Date] <= [Through Purchase Date]
AND ([Customer State Selection] = "All" OR [Seller Customer State] = [Customer State Selection])
```

| Control | Apply to | Keep outside its scope |
|---|---|---|
| Purchase date and customer state | Every KPI and chart, using the appropriate logical table | — |
| Order status | An optional status-specific detail sheet only, using Apply to Worksheets → Selected Worksheets or a targeted filter action | Marketplace KPI cards and all-status rate denominators |
| Seller selection | Seller dashboard detail sheet only, via Dashboard → Actions → Add Action → Filter on selected Seller ID. Clearing selection shows all values. | Overview, Fulfillment, rank and scatter cohort. This keeps ranks and median lines stable while inspecting one seller. |
| Minimum measurable orders | Seller rank and matrix only | Marketplace and fulfillment measures, seller detail population |

Display each dashboard’s filter scope near its controls. On the selection action, choose **Selected Fields** and map Seller ID to Seller ID. Keep the rank population independent of the selected-seller detail action.

## Verify locally before publishing

1. Open the saved `.twbx` in Tableau Public Desktop, refresh it and check all worksheets, source connections, navigation and active filter scopes. Confirm no missing charts or calculation errors.
2. With all customer states and the full date range, verify **99,441 orders**, **R$13,221,498.11** GMV, **625 canceled orders**, and **89,936 / 96,470 = 93.22691%** on time. Expected AOV is **R$137.04**. Use exact counts, R$0.01 and 0.01 percentage-point tolerances. Compare SQL, Excel and Tableau under identical scope. [Phase 1 evidence](../reports/PHASE_1.md)
3. For August 2018 verify 6,512 orders, 84 cancellations, R$838,576.64 GMV and 393 late of 6,351 measurable. For São Paulo across the full window verify 41,746 orders, 327 cancellations and R$5,067,633.16 GMV. Reset controls to full period and All.
4. Check 804 eligible sellers at the default threshold, median 54 seller orders and median late rate 5.26%. Raise the threshold, select and clear a seller, and verify only intended sheets change. Verify a multi-seller order counts once on Orders and once per involved seller on its own seller mark. [Seller analysis SQL](../sql/05_seller_analysis.sql)
5. To practice independently, duplicate the On-time Rate calc and build Late Rate from the eligible counts. Explain why a date with no measurable deliveries returns blank. Build a test view for August 2018 and derive its cancellation rate manually from 84 ÷ 6,512.

## Publish manually

Review the extract before publishing. The analytical exports and packaged extract carry anonymized row-level identifiers. Confirm the intended public exposure and CC BY-NC-SA 4.0 obligations before sharing. Add Olist attribution, the Kaggle source link, and the independent non-commercial portfolio disclosure to each dashboard. [Olist dataset and license](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

1. Save the local packaged workbook in `tableau/`.
2. In Tableau Public Desktop choose **Server → Tableau Public → Save to Tableau Public**, sign in and publish under your profile.
3. Open the published link signed out. Test navigation and filters and check what visitors can view or download. Record the verified URL in the project README after this check. [Tableau Public publishing help](https://help.tableau.com/current/pro/desktop/en-us/publish_tableaupublic.htm)
