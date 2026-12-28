# DAX Measures

All measures live in `_measure`. Code is also in `DAX/measures.dax`. Test values are computed from the data, not by running DAX.

## Total Sales
- **Business meaning:** Gross line value of all order lines.
- **Source:** fact_sales[line_total].
- **Filter context, assumptions, limits:** Any dimension. Includes Shipped and Processing orders. discount_pct is NOT deducted.

```DAX
Total Sales =
SUM ( fact_sales[line_total] )
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| 526,643.91 | 266,271.26 | 260,372.65 | 38,456.45 | 32,298.00 |

## Total Orders
- **Business meaning:** Number of orders.
- **Source:** fact_sales[order_id].
- **Filter context, assumptions, limits:** Not additive across products (one order has several lines).

```DAX
Total Orders =
DISTINCTCOUNT ( fact_sales[order_id] )
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| 80 | 40 | 40 | 4 | 6 |

## Units Sold
- **Business meaning:** Units ordered.
- **Source:** fact_sales[quantity].
- **Filter context, assumptions, limits:** Sales units, unrelated to inventory units.

```DAX
Units Sold =
SUM ( fact_sales[quantity] )
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| 1,095 | 546 | 549 | 67 | 50 |

## Total Cost
- **Business meaning:** Cost of the units ordered.
- **Source:** fact_sales[quantity], [unit_cost].
- **Filter context, assumptions, limits:** Assumes unit_cost is cost per unit.

```DAX
Total Cost =
SUMX ( fact_sales, fact_sales[quantity] * fact_sales[unit_cost] )
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| 332,204.07 | 169,216.20 | 162,987.87 | 25,412.52 | 19,520.93 |

## Gross Profit
- **Business meaning:** Sales less product cost.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Before discounts, freight and campaign spend.

```DAX
Gross Profit =
[Total Sales] - [Total Cost]
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| 194,439.84 | 97,055.06 | 97,384.78 | 13,043.93 | 12,777.07 |

## Profit Margin %
- **Business meaning:** Gross profit per unit of sales.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Blank when there are no sales.

```DAX
Profit Margin % =
DIVIDE ( [Gross Profit], [Total Sales] )
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| 36.92% | 36.45% | 37.40% | 33.92% | 39.56% |

## Average Order Value
- **Business meaning:** Average value of an order.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Under a product filter it is the product value per order containing it.

```DAX
Average Order Value =
DIVIDE ( [Total Sales], [Total Orders] )
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| 6,583.05 | 6,656.78 | 6,509.32 | 9,614.11 | 5,383.00 |

## Average Selling Price
- **Business meaning:** Weighted average price per unit.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Gross price, weighted by quantity.

```DAX
Average Selling Price =
DIVIDE ( [Total Sales], [Units Sold] )
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| 480.95 | 487.68 | 474.27 | 573.98 | 645.96 |

## Total Target
- **Business meaning:** Monthly revenue target.
- **Source:** fact_sales_targets.
- **Filter context, assumptions, limits:** Company level, whole months only. Blank by day, product, customer, city or order flag.

```DAX
Total Target =
VAR DaysShown = COUNTROWS ( dim_date )
VAR DaysInMonths = CALCULATE ( COUNTROWS ( dim_date ), ALL ( dim_date ), VALUES ( dim_date[year_month] ) )
VAR Unsupported =
    ISCROSSFILTERED ( dim_products ) || ISCROSSFILTERED ( dim_customer )
        || ISCROSSFILTERED ( dim_geo ) || ISCROSSFILTERED ( dim_order_flags )
        || DaysShown < DaysInMonths
RETURN IF ( NOT Unsupported, SUM ( fact_sales_targets[target_revenue] ) )
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| 552,000 | 280,000 | 272,000 | 40,000 | blank |

## Sales Variance
- **Business meaning:** Sales minus target.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Same grain limits as Total Target.

```DAX
Sales Variance =
IF ( NOT ISBLANK ( [Total Target] ), [Total Sales] - [Total Target] )
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| -25,356.09 | -13,728.74 | -11,627.35 | -1,543.55 | blank |

## Target Achievement %
- **Business meaning:** Share of target reached.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Same grain limits as Total Target.

```DAX
Target Achievement % =
IF ( NOT ISBLANK ( [Total Target] ), DIVIDE ( [Total Sales], [Total Target] ) )
```

| Overall | 2025 | 2026 | Oct 2026 | Product Team M047 |
|---|---|---|---|---|
| 95.41% | 95.10% | 95.73% | 96.14% | blank |

## YTD Sales
- **Business meaning:** Sales from 1 January to the end of the period.
- **Source:** dim_date, fact_sales.
- **Filter context, assumptions, limits:** Restarts every calendar year. Blank after the last sale date.

```DAX
YTD Sales =
VAR LastSale = CALCULATE ( MAX ( fact_sales[order_date] ), ALL ( fact_sales ) )
RETURN IF ( MIN ( dim_date[date] ) <= LastSale, TOTALYTD ( [Total Sales], dim_date[date] ) )
```

## MTD Sales
- **Business meaning:** Sales from the 1st of the month.
- **Source:** dim_date, fact_sales.
- **Filter context, assumptions, limits:** Most useful by day.

```DAX
MTD Sales =
VAR LastSale = CALCULATE ( MAX ( fact_sales[order_date] ), ALL ( fact_sales ) )
RETURN IF ( MIN ( dim_date[date] ) <= LastSale, TOTALMTD ( [Total Sales], dim_date[date] ) )
```

## Previous Month Sales
- **Business meaning:** Sales of the month before.
- **Source:** dim_date, fact_sales.
- **Filter context, assumptions, limits:** Only with one month in context. Blank if that month had no sales (Aug 2025).

```DAX
Previous Month Sales =
IF ( HASONEVALUE ( dim_date[year_month] ), CALCULATE ( [Total Sales], PREVIOUSMONTH ( dim_date[date] ) ) )
```

## MoM Growth %
- **Business meaning:** Month-over-month change.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Blank when either month has no sales.

```DAX
MoM Growth % =
VAR Prior = [Previous Month Sales]
RETURN IF ( NOT ISBLANK ( [Total Sales] ), DIVIDE ( [Total Sales] - Prior, Prior ) )
```

## Previous Year Sales
- **Business meaning:** Same dates one year earlier.
- **Source:** dim_date, fact_sales.
- **Filter context, assumptions, limits:** Stops at the last sale date so partial years compare like for like. Needs one year in context.

```DAX
Previous Year Sales =
VAR LastSale = CALCULATE ( MAX ( fact_sales[order_date] ), ALL ( fact_sales ) )
VAR Comparable = FILTER ( VALUES ( dim_date[date] ), dim_date[date] <= LastSale )
RETURN IF ( HASONEVALUE ( dim_date[year] ), CALCULATE ( [Total Sales], SAMEPERIODLASTYEAR ( Comparable ) ) )
```

## YoY Growth %
- **Business meaning:** Year-over-year change.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Blank for 2025 (no 2024 data).

```DAX
YoY Growth % =
VAR Prior = [Previous Year Sales]
RETURN IF ( NOT ISBLANK ( [Total Sales] ), DIVIDE ( [Total Sales] - Prior, Prior ) )
```

## Closing Stock
- **Business meaning:** Stock at the latest monthly snapshot.
- **Source:** fact_inventory.
- **Filter context, assumptions, limits:** Semi-additive: never summed over months. 2025 only. Assumes stock_qty is a month snapshot.

```DAX
Closing Stock =
VAR LastSnapshot = CALCULATE ( MAX ( fact_inventory[month_date] ), REMOVEFILTERS ( dim_products ) )
RETURN CALCULATE ( SUM ( fact_inventory[stock_qty] ), dim_date[date] = LastSnapshot )
```

## Campaign Spend
- **Business meaning:** Money spent on campaigns.
- **Source:** fact_campaign_spend.
- **Filter context, assumptions, limits:** By campaign, channel and date.

```DAX
Campaign Spend =
SUM ( fact_campaign_spend[spend] )
```

## Impressions
- **Business meaning:** Ad or email impressions.
- **Source:** fact_campaign_spend.
- **Filter context, assumptions, limits:** Additive.

```DAX
Impressions =
SUM ( fact_campaign_spend[impressions] )
```

## Clicks
- **Business meaning:** Clicks.
- **Source:** fact_campaign_spend.
- **Filter context, assumptions, limits:** Additive.

```DAX
Clicks =
SUM ( fact_campaign_spend[clicks] )
```

## CTR %
- **Business meaning:** Click-through rate.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Ratio of totals, not an average of daily rates.

```DAX
CTR % =
DIVIDE ( [Clicks], [Impressions] )
```

## Cost per Click
- **Business meaning:** Spend per click.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Channels are not directly comparable.

```DAX
Cost per Click =
DIVIDE ( [Campaign Spend], [Clicks] )
```

## Campaign Budget
- **Business meaning:** Planned budget.
- **Source:** dim_campaign[budget].
- **Filter context, assumptions, limits:** Not filtered by date.

```DAX
Campaign Budget =
SUM ( dim_campaign[budget] )
```

## Budget Used %
- **Business meaning:** Spend against budget.
- **Source:** Measures.
- **Filter context, assumptions, limits:** Blank under a date filter because budget has no daily split.

```DAX
Budget Used % =
IF ( NOT ISCROSSFILTERED ( dim_date ), DIVIDE ( [Campaign Spend], [Campaign Budget] ) )
```

## Promoted Products
- **Business meaning:** Distinct known products covered by campaigns.
- **Source:** fact_promotion_coverage.
- **Filter context, assumptions, limits:** Unmatched SKU DSC-001 excluded. Coverage is not sales attribution.

```DAX
Promoted Products =
CALCULATE ( DISTINCTCOUNT ( fact_promotion_coverage[product_key] ), fact_promotion_coverage[product_key] > 0 )
```
