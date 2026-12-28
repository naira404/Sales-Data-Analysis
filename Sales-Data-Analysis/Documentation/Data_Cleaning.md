# Data Cleaning and Transformation

Main query code: [power_query.m](../PowerBI/power_query.m). Staging queries are stored in the PBIX.

| Step | Reason |
|---|---|
| Append `ORDERS_2025` and `ORDERS_2026` | One order history |
| Remove `LegacyRef`, `GiftMessage`, `OrderNotes` from the combined orders | Not used in analysis |
| Set data types on imported columns | Correct aggregation and dates |
| Trim city and region text; keep distinct cities | Reliable joins to `dim_geo` |
| Keep primary customer contacts; add credit details, address, region | One row per customer |
| Exclude customer 9999 and product `ZZZ-000` | Test records |
| Exclude two duplicate product source records | Unique product names |
| Split the category and subcategory text | Category analysis |
| Add placeholder rows for sold products missing from the master; drop `hash_key` | No sales lost in joins |
| Aggregate shipments and payments per order before merging | Prevent multiplied rows |
| Unpivot monthly inventory columns | One row per product and month |
| Split the promoted SKU list | One row per campaign and SKU |
| Disable load for raw staging queries | Cleaner model |
