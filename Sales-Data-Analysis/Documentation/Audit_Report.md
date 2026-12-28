# Audit Report

Status "Fixed in TMDL script" takes effect only after `PowerBI/model_update.tmdl` is applied in Power BI Desktop.

| Problem | Cause | Impact | Action | Status |
|---|---|---|---|---|
| dim_date[quarter] (text) related to fact_campaign_spend[date] | Wrong column picked | Campaign spend cannot be filtered by date | Point to dim_date[date] | Fixed in TMDL script |
| fact_order_process[order_date] related to dim_date[quarter], many-to-many, both directions | Wrong column picked | Order process results wrong by date | Many-to-one to dim_date[date] | Fixed in TMDL script |
| fact_sales_targets[month_date] related to dim_date[month_no], inactive | Wrong column picked | Targets ignore the calendar | Active relationship on date | Fixed in TMDL script |
| No relationship from fact_sales to dim_geo | Missing | Ship region cannot filter sales | Add ship (active) and bill (inactive) | Fixed in TMDL script |
| fact_promotion_coverage not related to dim_products | Missing | Coverage cannot be analysed by product | Add relationship | Fixed in TMDL script |
| security filters both dim_geo and dim_customer | Two routes to fact_sales once geography is linked | Ambiguous filter path | Deactivate dim_geo to security | Fixed in TMDL script |
| No RLS role exists in the model | No role defined | security table restricts nobody | Add a role only if needed | Open (optional) |
| line_total = quantity x unit_price even when discount_pct > 0 | Source definition | Discount meaning is unproven; net sales cannot be claimed | Confirm with the data owner | Open, documented |
| Targets are 94% to 102% of actuals every month | Data looks derived or synthetic | Target analysis has limited meaning | State it openly | Documented |
| Total Target repeats or misleads below company-month grain | Monthly grain | Wrong achievement by day or product | Return blank | Fixed in TMDL script |
| DIVIDE(...,0) shows 0% where there is no data | Alternate result argument | False zeros | Return blank | Fixed in TMDL script |
| No PY, YoY, MoM %, MTD or inventory and campaign measures | Not built yet | Analysis incomplete | Add measures | Fixed in TMDL script |
| dim_date not marked as a date table; month_name not sorted | Model settings | Time intelligence and month order at risk | Two manual clicks | Manual step |
| Inventory covers 2025 only and 24 products | Source | No 2026 stock analysis | Label the page | Documented |
| Promotion SKU DSC-001 has no product | Not in product master | One coverage row is unknown (-1) | Keep and exclude from product count | Documented |
| 3 sold products missing from product master (687.50) | Source | Category UNKNOWN | Kept as placeholder rows | Already handled |
| Product master has 4 rows with null code, price, supplier | Unknown and placeholder rows | Expected | None | OK |
| Order process nulls in shipment, invoice, payment fields | Events not yet happened | Averages cover completed events only | Keep as blank | OK |
| Duplicates and row multiplication | Checked | Keys unique; 200 sales lines; line totals match order headers | None | OK |
