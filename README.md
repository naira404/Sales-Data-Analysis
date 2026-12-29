# Sales Data Analysis with Power BI

<p align="center">
  <img src="/dashboard-preview.png" alt="Static Python-generated preview of sales, profit, target and product results" width="100%">
</p>

<p align="center">
  <em><strong>Static preview generated with Python from the model data. This is not a Power BI Desktop screenshot.</strong></em>
</p>

<p align="center">
  Sales performance at a glance: revenue against monthly targets, leading products, customer regions and product categories.
</p>

An end-to-end analytics project: from a multi-sheet Excel workbook to a data model, DAX measures and a five-page interactive report.

> **Verification status:** source data was reconciled outside Power BI. DAX results and report visuals are not yet verified in Power BI Desktop.

## Project Overview
| Item | Detail |
|---|---|
| Period | Orders from February 2025 to October 2026 |
| Volume | 80 orders, 200 order lines |
| Model | 6 fact tables, 6 dimension tables |
| Measures | 26 |
| Report pages | Sales Overview, Products, Customers, Inventory, Campaigns |

## Business Problem
Sales, targets, shipments, payments, inventory and campaigns are held in separate sheets, so performance is hard to see in one place.

## Project Objectives
- Track sales, cost and gross profit.
- Compare monthly sales with targets.
- Identify leading products and customers.
- Monitor stock levels and campaign spend.

## Dataset Description
An Excel workbook covering orders, order lines, customers, products, targets, shipments, invoices, payments, 2025 inventory snapshots and marketing campaigns. It appears to be practice data. The currency is not stated. **The workbook is not included in this repository.**

## Tools & Technologies
Power BI Desktop, Power Query (M), DAX, TMDL, Microsoft Excel.

## Data Cleaning & Transformation
- Combined the 2025 and 2026 order sheets.
- Standardised city and region text.
- Removed known test and duplicate records.
- Aggregated shipments and payments to one row per order before merging.
- Unpivoted inventory months and split the promoted SKU list.

Details: [Data_Cleaning.md](Sales-Data-Analysis/Documentation/Data_Cleaning.md)

## Data Modeling (Star Schema)
| Fact table | Grain (one row per) |
|---|---|
| `fact_sales` | order line |
| `fact_order_process` | order |
| `fact_sales_targets` | month |
| `fact_inventory` | product and month |
| `fact_campaign_spend` | campaign and day |
| `fact_promotion_coverage` | campaign and SKU |

Dimensions: `dim_date`, `dim_customer`, `dim_products`, `dim_geo`, `dim_order_flags`, `dim_campaign`.

The fact tables share dimensions, so this is a fact constellation built on star-schema principles. Details: [Data_Model.md](Sales-Data-Analysis/Documentation/Data_Model.md)

## DAX Measures
| Area | Examples |
|---|---|
| Sales and profit | Total Sales, Gross Profit, Profit Margin % |
| Targets | Total Target, Sales Variance, Target Achievement % |
| Time intelligence | YTD Sales, MoM Growth %, YoY Growth % |
| Inventory and campaigns | Closing Stock, CTR %, Cost per Click |

Formulas and explanations: [DAX_Measures.md](Sales-Data-Analysis/Documentation/DAX_Measures.md)

## Dashboard Features
- Five pages, each built around business questions.
- Slicers for year, category, region, segment and channel.
- Targets shown only at the company-month level they were set for.

## Key Business Insights
- **Sales grew on a like-for-like basis.** Jan-Oct 2026: 260,373 vs 193,879 (+34.3%), while full years look flat because Nov-Dec 2026 is not in the data.
- **The overall target was narrowly missed.** 95.4% achieved, variance -25,356; 1 of 20 months reached target.
- **Revenue swings strongly by month.** Highest 2025-04 (47,073), lowest 2026-06 (6,133).
- **Top 10 products carry a large share.** 40.5% of sales from 10 of 61 products sold; leader Team M047 (32,298).
- **Margin is consistent across categories.** Overall 36.9%; categories (excluding UNKNOWN) range 35.7% to 38.2%.
- **Customer regions moved in opposite directions.** Jan-Oct, Middle East 63,456 to 18,391; Asia Pacific 29,321 to 74,526.

More evidence and recommendations: [Business_Insights.md](Sales-Data-Analysis/Documentation/Business_Insights.md)

## Project Screenshots
### Main dashboard
![Sales overview dashboard](Sales-Data-Analysis/Screenshots/dashboard.png)

### Data model
![Data model relationships](Sales-Data-Analysis/Screenshots/data_model.png)

## How to Open and Run the Project
Requirements: Windows and Power BI Desktop (June 2026 or later).

1. Clone or download the repository.
2. Open `PowerBI/Sales_Analysis.pbix`. The data is imported, so viewing does not need the workbook.
3. If the measures are missing, open TMDL view, paste `PowerBI/model_update.tmdl` and select **Apply**.
4. Mark `dim_date` as a date table on `date`, and sort `month_name` by `month_no`.
5. Refreshing requires your own copy of the workbook and an updated source path.

## Limitations and Assumptions
- `line_total` equals quantity × unit price even when a discount is recorded, so sales are **not** presented as net of discount.
- `unit_cost` is assumed to be cost per unit.
- Targets sit between about 94% and 102% of actual sales each month and may be derived from them.
- Inventory covers 24 products in 2025 only.
- Campaign data has no revenue attribution, so return on investment is not calculated.
- The sample is small; growth rates should be read with caution.

## Repository Structure
| Folder | Content |
|---|---|
| `PowerBI/` | Report file, TMDL model script, Power Query code |
| `DAX/` | All measures |
| `Documentation/` | Audit, cleaning, model, measures, validation, insights |
| `Screenshots/` | Report and model screenshots |
