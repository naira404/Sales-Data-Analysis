# Data Model

## Grain
| Fact | One row per |
|---|---|
| fact_sales (200) | order line |
| fact_order_process (80) | order, shipments and payments aggregated first |
| fact_sales_targets (20) | month, dated on day 1 |
| fact_inventory (288) | product and month (24 x 12, 2025) |
| fact_campaign_spend (140) | campaign and day |
| fact_promotion_coverage (30) | campaign and SKU (factless) |

Dimensions: dim_date (daily, 2025-2026), dim_customer, dim_products, dim_geo, dim_order_flags, dim_campaign.

## Relationships (after the script)
All are many-to-one with single direction.

| From | To | Active |
|---|---|---|
| fact_sales.order_date, customer_id, product_key, flag_key, ship_geo_key | matching dimension | Yes |
| fact_sales.bill_geo_key | dim_geo.geo_key | No (role playing) |
| fact_order_process.order_date, customer_id, flag_key | matching dimension | Yes |
| fact_sales_targets.month_date, fact_inventory.month_date, fact_campaign_spend.date | dim_date.date | Yes |
| fact_inventory.product_key, fact_promotion_coverage.product_key | dim_products | Yes |
| fact_campaign_spend.campaign_key, fact_promotion_coverage.campaign_key | dim_campaign | Yes |
| dim_customer.region | security.region | Yes (for future RLS) |
| dim_geo.region | security.region | No (avoids two filter paths) |
| dim_customer.city | dim_geo.city | No |
| fact_sales.order_id | fact_order_process.order_id | No |

The last four rows are not classic star schema: security and fact-to-fact links are kept from the original model and documented rather than deleted.
