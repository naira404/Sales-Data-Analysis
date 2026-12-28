
// ===== order_line_items (load: no) =====
let
    Source = Excel.Workbook(File.Contents("C:\path\to\your\dataset.xlsx"), null, true),
    Sheet = Source{[Item = "order_line_items", Kind = "Sheet"]}[Data],
    Promoted = Table.PromoteHeaders(Sheet, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Promoted, {{"LineID", type text}, {"OrderID", type text}, {"ProductName", type text}, {"Quantity", Int64.Type}, {"UnitPrice", type number}, {"UnitCost", type number}, {"DiscountPct", type number}, {"LineTotal", type number}}),
    Trimmed = Table.TransformColumns(Typed, {{"LineID", Text.Trim, type text}, {"OrderID", Text.Trim, type text}, {"ProductName", Text.Trim, type text}})
in
    Trimmed

// ===== dim_customer (load: yes) =====
let
    Source = Excel.Workbook(File.Contents("C:\path\to\your\dataset.xlsx"), null, true),
    CUST_MASTER_Sheet = Source{[Item="CUST_MASTER",Kind="Sheet"]}[Data],
    #"Promoted Headers" = Table.PromoteHeaders(CUST_MASTER_Sheet, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"CustomerID", Int64.Type}, {"CustomerName", type text}, {"Segment", type text}, {"AddressID", Int64.Type}, {"AccountManager", type text}, {"PaymentTerms", type text}, {"hash_key", type text}, {"source_id", type text}}),
    #"Merged Queries" = Table.NestedJoin(#"Changed Type", {"CustomerID"}, customer_contacts, {"CustomerID"}, "customer_contacts", JoinKind.LeftOuter),
    #"Expanded customer_contacts" = Table.ExpandTableColumn(#"Merged Queries", "customer_contacts", {"ContactName", "Email", "IsPrimary"}, {"customer_contacts.ContactName", "customer_contacts.Email", "customer_contacts.IsPrimary"}),
    #"Filtered Rows" = Table.SelectRows(#"Expanded customer_contacts", each ([customer_contacts.IsPrimary] <> false) and ([CustomerID] <> 9999)),
    #"Merged Queries1" = Table.NestedJoin(#"Filtered Rows", {"CustomerID"}, user_details, {"UserID"}, "user_details", JoinKind.LeftOuter),
    #"Expanded user_details" = Table.ExpandTableColumn(#"Merged Queries1", "user_details", {"CreditLimit", "Phone"}, {"user_details.CreditLimit", "user_details.Phone"}),
    #"Removed Columns" = Table.RemoveColumns(#"Expanded user_details",{"hash_key", "customer_contacts.IsPrimary"}),
    #"Merged Queries2" = Table.NestedJoin(#"Removed Columns", {"AddressID"}, Address, {"AddressID"}, "Address", JoinKind.LeftOuter),
    #"Expanded Address" = Table.ExpandTableColumn(#"Merged Queries2", "Address", {"Street", "CityName"}, {"Address.Street", "Address.CityName"}),
    #"Merged Queries3" = Table.NestedJoin(#"Expanded Address", {"Address.CityName"}, cities, {"CityName"}, "cities", JoinKind.LeftOuter),
    #"Expanded cities" = Table.ExpandTableColumn(#"Merged Queries3", "cities", {"RegionName"}, {"cities.RegionName"}),
    #"Removed Columns1" = Table.RemoveColumns(#"Expanded cities",{"AddressID"}),
    #"Renamed Columns" = Table.RenameColumns(#"Removed Columns1",{{"CustomerID", "customer_iD"}, {"CustomerName", "customer_name"}, {"Segment", "segment"}, {"AccountManager", "account_manager"}, {"PaymentTerms", "payment_terms"}, {"cities.RegionName", "region"}, {"customer_contacts.ContactName", "contact_name"}, {"customer_contacts.Email", "email"}}),
    #"Model Names" = Table.RenameColumns(#"Renamed Columns", {{"customer_iD", "customer_id"}, {"user_details.CreditLimit", "credit_limit"}, {"user_details.Phone", "phone"}, {"Address.Street", "street"}, {"Address.CityName", "city"}})
in
    #"Model Names"

// ===== dim_products (load: yes) =====
let
    Source = products,
    NoTest = Table.SelectRows(Source, each [ProductCode] <> "ZZZ-000" and [source_id] <> "SAP-099001" and [source_id] <> "SAP-099002"),
    Merged = Table.NestedJoin(NoTest, {"SubcategoryName"}, subcategories, {"subcategory"}, "s", JoinKind.LeftOuter),
    Expanded = Table.ExpandTableColumn(Merged, "s", {"category"}, {"categories"}),
    Indexed = Table.AddIndexColumn(Expanded, "product_key", 1, 1, Int64.Type),
    Renamed = Table.RenameColumns(Indexed, {{"ProductCode", "product_code"}, {"ProductName", "product_name"}, {"Brand", "brand"}, {"SubcategoryName", "subcategory_name"}, {"UnitPrice", "unit_price"}, {"PrimarySupplier", "primary_supplier"}}),
    Upper = Table.TransformColumns(Renamed, {{"categories", Text.Upper, type text}}),
    Master = Table.SelectColumns(Upper, {"product_key", "product_code", "product_name", "brand", "categories", "subcategory_name", "unit_price", "primary_supplier", "source_id"}),
    // Names that were sold but are missing from the product master
    MissingNames = List.Sort(List.Difference(List.Distinct(order_line_items[ProductName]), Master[product_name])),
    MissingRows = List.Transform(List.Positions(MissingNames), (i) => {1001 + i, null, MissingNames{i}, "Unknown", "UNKNOWN", "Unknown", null, null, null}),
    UnknownRow = {{-1, null, "Unknown Product", "Unknown", "UNKNOWN", "Unknown", null, null, null}},
    Extra = #table(Value.Type(Master), UnknownRow & MissingRows),
    Result = Table.Combine({Master, Extra})
in
    Result

// ===== dim_order_flags (load: yes) =====
let
    Source = orders,
    #"Removed Columns" = Table.RemoveColumns(Source,{"OrderID", "CustomerCity", "CustomerName", "OrderDate", "BillToCity", "ShipToCity", "RegionName", "OrderTotal", "SourceFile"}),
    #"Removed Duplicates" = Table.Distinct(#"Removed Columns"),
    #"Added Index" = Table.AddIndexColumn(#"Removed Duplicates", "Index", 1, 1, Int64.Type),
    #"Renamed Columns" = Table.RenameColumns(#"Added Index",{{"Index", "flag_key"}}),
    #"Reordered Columns" = Table.ReorderColumns(#"Renamed Columns",{"flag_key", "OrderChannel", "Status", "Priority"}),
    #"Merged Queries" = Table.NestedJoin(#"Reordered Columns", {"OrderChannel"}, channels, {"channel_code"}, "channels", JoinKind.LeftOuter),
    #"Expanded channels" = Table.ExpandTableColumn(#"Merged Queries", "channels", {"channel_name"}, {"channels.channel_name"}),
    #"Removed Columns1" = Table.RemoveColumns(#"Expanded channels",{"OrderChannel"}),
    #"Reordered Columns1" = Table.ReorderColumns(#"Removed Columns1",{"flag_key", "channels.channel_name", "Status", "Priority"}),
    #"Merged Queries1" = Table.NestedJoin(#"Reordered Columns1", {"channels.channel_name"}, channels, {"channel_name"}, "channels", JoinKind.LeftOuter),
    #"Expanded channels1" = Table.ExpandTableColumn(#"Merged Queries1", "channels", {"channel_code"}, {"channels.channel_code"}),
    #"Renamed Columns1" = Table.RenameColumns(#"Expanded channels1",{{"channels.channel_code", "channel_code"}}),
    #"Model Names" = Table.RenameColumns(#"Renamed Columns1", {{"channels.channel_name", "channel_name"}, {"Status", "status"}, {"Priority", "priority"}})
in
    #"Model Names"

// ===== dim_geo (load: yes) =====
let
    Trimmed = Table.TransformColumns(cities, {{"CityName", Text.Trim, type text}, {"RegionName", Text.Trim, type text}}),
    Distinct = Table.Distinct(Table.SelectRows(Trimmed, each [CityName] <> null), {"CityName"}),
    Sorted = Table.Sort(Distinct, {{"CityName", Order.Ascending}}),
    Indexed = Table.AddIndexColumn(Sorted, "geo_key", 1, 1, Int64.Type),
    Renamed = Table.RenameColumns(Indexed, {{"CityName", "city"}, {"RegionName", "region"}}),
    Result = Table.ReorderColumns(Renamed, {"geo_key", "city", "region"})
in
    Result

// ===== dim_campaign (load: yes) =====
let
    Columns = Table.SelectColumns(CAMPAIGN_LOG, {"CampaignName", "Channel", "StartDate", "EndDate", "Budget"}),
    Distinct = Table.Distinct(Columns),
    Sorted = Table.Sort(Distinct, {{"StartDate", Order.Ascending}, {"CampaignName", Order.Ascending}}),
    Indexed = Table.AddIndexColumn(Sorted, "campaign_key", 1, 1, Int64.Type),
    Result = Table.RenameColumns(Indexed, {{"CampaignName", "campaign_name"}, {"Channel", "channel"}, {"StartDate", "start_date"}, {"EndDate", "end_date"}, {"Budget", "budget"}})
in
    Result

// ===== dim_date (load: yes) =====
let
    Start = #date(2025, 1, 1),
    End = #date(2026, 12, 31),
    Dates = List.Dates(Start, Duration.Days(End - Start) + 1, #duration(1, 0, 0, 0)),
    AsTable = Table.FromList(Dates, Splitter.SplitByNothing(), type table [date = date]),
    Year = Table.AddColumn(AsTable, "year", each Date.Year([date]), Int64.Type),
    Quarter = Table.AddColumn(Year, "quarter", each "Q" & Text.From(Date.QuarterOfYear([date])), type text),
    MonthNo = Table.AddColumn(Quarter, "month_no", each Date.Month([date]), Int64.Type),
    MonthName = Table.AddColumn(MonthNo, "month_name", each Date.ToText([date], "MMM", "en-US"), type text),
    YearMonth = Table.AddColumn(MonthName, "year_month", each Date.ToText([date], "yyyy-MM", "en-US"), type text)
in
    YearMonth

// ===== fact_sales (load: yes) =====
let
    Source = order_line_items,
    M1 = Table.NestedJoin(Source, {"OrderID"}, orders, {"OrderID"}, "o", JoinKind.LeftOuter),
    E1 = Table.ExpandTableColumn(M1, "o", {"CustomerName", "ShipToCity", "BillToCity", "OrderDate", "OrderChannel", "Status", "Priority"}),
    M2 = Table.NestedJoin(E1, {"CustomerName"}, dim_customer, {"customer_name"}, "c", JoinKind.LeftOuter),
    E2 = Table.ExpandTableColumn(M2, "c", {"customer_id"}),
    M3 = Table.NestedJoin(E2, {"ProductName"}, dim_products, {"product_name"}, "p", JoinKind.LeftOuter),
    E3 = Table.ExpandTableColumn(M3, "p", {"product_key"}),
    M4 = Table.NestedJoin(E3, {"OrderChannel", "Status", "Priority"}, dim_order_flags, {"channel_code", "status", "priority"}, "f", JoinKind.LeftOuter),
    E4 = Table.ExpandTableColumn(M4, "f", {"flag_key"}),
    M5 = Table.NestedJoin(E4, {"ShipToCity"}, dim_geo, {"city"}, "s", JoinKind.LeftOuter),
    E5 = Table.ExpandTableColumn(M5, "s", {"geo_key"}, {"ship_geo_key"}),
    M6 = Table.NestedJoin(E5, {"BillToCity"}, dim_geo, {"city"}, "b", JoinKind.LeftOuter),
    E6 = Table.ExpandTableColumn(M6, "b", {"geo_key"}, {"bill_geo_key"}),
    DateOnly = Table.AddColumn(E6, "order_date", each Date.From([OrderDate]), type date),
    Renamed = Table.RenameColumns(DateOnly, {{"LineID", "line_id"}, {"OrderID", "order_id"}, {"Quantity", "quantity"}, {"UnitPrice", "unit_price"}, {"UnitCost", "unit_cost"}, {"DiscountPct", "discount_pct"}, {"LineTotal", "line_total"}}),
    Result = Table.SelectColumns(Renamed, {"line_id", "order_id", "order_date", "customer_id", "product_key", "flag_key", "ship_geo_key", "bill_geo_key", "quantity", "unit_price", "unit_cost", "discount_pct", "line_total"})
in
    Result

// ===== fact_order_process (load: yes) =====
let
    // Aggregate to one row per order BEFORE merging, so split shipments and second payments cannot multiply rows
    Ship = Table.Group(shipments, {"OrderID"}, {
        {"shipment_count", each Table.RowCount(_), Int64.Type},
        {"first_ship_date", each List.Min([ShipDate]), type nullable date},
        {"delivery_date", each if List.NonNullCount([DeliveryDate]) < Table.RowCount(_) then null else List.Max([DeliveryDate]), type nullable date}}),
    Pay = Table.Group(payments, {"InvoiceID"}, {
        {"payment_count", each Table.RowCount(_), Int64.Type},
        {"first_payment_date", each List.Min([PayDate]), type nullable date},
        {"last_payment_date", each List.Max([PayDate]), type nullable date},
        {"paid_amount", each List.Sum([Amount]), type nullable number}}),
    M1 = Table.NestedJoin(orders, {"OrderID"}, INVOICES, {"OrderID"}, "i", JoinKind.LeftOuter),
    E1 = Table.ExpandTableColumn(M1, "i", {"InvoiceID", "InvoiceDate", "Amount"}, {"InvoiceID", "invoice_date", "invoice_amount"}),
    M2 = Table.NestedJoin(E1, {"InvoiceID"}, Pay, {"InvoiceID"}, "p", JoinKind.LeftOuter),
    E2 = Table.ExpandTableColumn(M2, "p", {"payment_count", "first_payment_date", "last_payment_date", "paid_amount"}),
    M3 = Table.NestedJoin(E2, {"OrderID"}, Ship, {"OrderID"}, "s", JoinKind.LeftOuter),
    E3 = Table.ExpandTableColumn(M3, "s", {"shipment_count", "first_ship_date", "delivery_date"}),
    M4 = Table.NestedJoin(E3, {"CustomerName"}, dim_customer, {"customer_name"}, "c", JoinKind.LeftOuter),
    E4 = Table.ExpandTableColumn(M4, "c", {"customer_id"}),
    M5 = Table.NestedJoin(E4, {"OrderChannel", "Status", "Priority"}, dim_order_flags, {"channel_code", "status", "priority"}, "f", JoinKind.LeftOuter),
    E5 = Table.ExpandTableColumn(M5, "f", {"flag_key"}),
    D0 = Table.AddColumn(E5, "order_date", each Date.From([OrderDate]), type date),
    D1 = Table.AddColumn(D0, "days_to_ship", each if [first_ship_date] = null then null else Duration.Days([first_ship_date] - [order_date]), Int64.Type),
    D2 = Table.AddColumn(D1, "days_to_deliver", each if [delivery_date] = null then null else Duration.Days([delivery_date] - [order_date]), Int64.Type),
    D3 = Table.AddColumn(D2, "days_to_pay", each if [first_payment_date] = null then null else Duration.Days([first_payment_date] - [invoice_date]), Int64.Type),
    D4 = Table.AddColumn(D3, "payment_status", each
        if [InvoiceID] = null then "Not invoiced"
        else if [paid_amount] = null then "Unpaid"
        else if [paid_amount] - [invoice_amount] > 0.005 then "Overpaid - review"
        else if [invoice_amount] - [paid_amount] > 0.005 then "Partially paid"
        else "Paid", type text),
    Renamed = Table.RenameColumns(D4, {{"OrderID", "order_id"}, {"InvoiceID", "invoice_id"}, {"OrderTotal", "order_total"}}),
    Result = Table.SelectColumns(Renamed, {"order_id", "invoice_id", "customer_id", "flag_key", "order_date", "first_ship_date", "delivery_date", "invoice_date", "first_payment_date", "last_payment_date", "order_total", "invoice_amount", "paid_amount", "shipment_count", "payment_count", "days_to_ship", "days_to_deliver", "days_to_pay", "payment_status"})
in
    Result

// ===== fact_inventory (load: yes) =====
let
    Promoted = Table.PromoteHeaders(inventory, [PromoteAllScalars = true]),
    Unpivoted = Table.UnpivotOtherColumns(Promoted, {"ProductName"}, "month", "stock_qty"),
    Month = Table.AddColumn(Unpivoted, "month_date", each #date(Number.From(Text.Start(Text.From([month]), 4)), Number.From(Text.End(Text.From([month]), 2)), 1), type date),
    Qty = Table.TransformColumnTypes(Month, {{"stock_qty", Int64.Type}}),
    Merged = Table.NestedJoin(Qty, {"ProductName"}, dim_products, {"product_name"}, "p", JoinKind.LeftOuter),
    Expanded = Table.ExpandTableColumn(Merged, "p", {"product_key"}),
    Result = Table.SelectColumns(Expanded, {"product_key", "month_date", "stock_qty"})
in
    Result

// ===== fact_campaign_spend (load: yes) =====
let
    Merged = Table.NestedJoin(CAMPAIGN_LOG, {"CampaignName"}, dim_campaign, {"campaign_name"}, "c", JoinKind.LeftOuter),
    Expanded = Table.ExpandTableColumn(Merged, "c", {"campaign_key"}),
    Renamed = Table.RenameColumns(Expanded, {{"Date", "date"}, {"Impressions", "impressions"}, {"Clicks", "clicks"}, {"Spend", "spend"}}),
    Result = Table.SelectColumns(Renamed, {"campaign_key", "date", "impressions", "clicks", "spend"})
in
    Result

// ===== fact_promotion_coverage (load: yes) =====
let
    Promoted = Table.PromoteHeaders(campaign_skus, [PromoteAllScalars = true]),
    Split = Table.TransformColumns(Promoted, {{"PromotedSKUs", each List.Transform(Text.Split(_, ","), Text.Trim)}}),
    Rows = Table.ExpandListColumn(Split, "PromotedSKUs"),
    M1 = Table.NestedJoin(Rows, {"CampaignName"}, dim_campaign, {"campaign_name"}, "c", JoinKind.LeftOuter),
    E1 = Table.ExpandTableColumn(M1, "c", {"campaign_key"}),
    M2 = Table.NestedJoin(E1, {"PromotedSKUs"}, dim_products, {"product_code"}, "p", JoinKind.LeftOuter),
    E2 = Table.ExpandTableColumn(M2, "p", {"product_key"}),
    Unknown = Table.ReplaceValue(E2, null, -1, Replacer.ReplaceValue, {"product_key"}),
    Renamed = Table.RenameColumns(Unknown, {{"PromotedSKUs", "sku_code"}}),
    Result = Table.SelectColumns(Renamed, {"campaign_key", "product_key", "sku_code"})
in
    Result

// ===== fact_sales_targets (load: yes) =====
let
    Result = Table.RenameColumns(sales_targets, {{"Period", "month_date"}, {"TargetRevenue", "target_revenue"}})
in
    Result

// ===== security (load: yes) =====
let
    Source = Excel.Workbook(File.Contents("C:\path\to\your\dataset.xlsx"), null, true),
    Sheet = Source{[Item = "security", Kind = "Sheet"]}[Data],
    Promoted = Table.PromoteHeaders(Sheet, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Promoted, {{"UserEmail", type text}, {"Region", type text}}),
    Result = Table.RenameColumns(Typed, {{"UserEmail", "user_email"}, {"Region", "region"}})
in
    Result

// ===== _measure (load: yes) =====
let
    Result = #table(type table [placeholder = text], {{null}})
in
    Result

// ===== validation_report (load: no) =====
let
    Check = (name, expected, actual) => {name, expected, actual, if Number.Abs(expected - actual) < 0.01 then "PASS" else "FAIL"},
    Nulls = (t, col) => List.Count(List.Select(Table.Column(t, col), each _ = null)),
    Dups = (t, cols) => Table.RowCount(t) - Table.RowCount(Table.Distinct(t, cols)),
    Rows = {
        Check("fact_sales rows = source lines", Table.RowCount(order_line_items), Table.RowCount(fact_sales)),
        Check("duplicate line_id", 0, Dups(fact_sales, {"line_id"})),
        Check("line_total sum = source", List.Sum(order_line_items[LineTotal]), List.Sum(fact_sales[line_total])),
        Check("line_total sum = order headers", List.Sum(orders[OrderTotal]), List.Sum(fact_sales[line_total])),
        Check("sales: missing customer", 0, Nulls(fact_sales, "customer_id")),
        Check("sales: missing product", 0, Nulls(fact_sales, "product_key")),
        Check("sales: missing flag", 0, Nulls(fact_sales, "flag_key")),
        Check("sales: missing ship city", 0, Nulls(fact_sales, "ship_geo_key")),
        Check("sales: missing bill city", 0, Nulls(fact_sales, "bill_geo_key")),
        Check("duplicate customer_id", 0, Dups(dim_customer, {"customer_id"})),
        Check("duplicate customer_name", 0, Dups(dim_customer, {"customer_name"})),
        Check("duplicate product_key", 0, Dups(dim_products, {"product_key"})),
        Check("duplicate product_name", 0, Dups(dim_products, {"product_name"})),
        Check("duplicate flag combination", 0, Dups(dim_order_flags, {"channel_code", "status", "priority"})),
        Check("fact_order_process rows = orders", Table.RowCount(orders), Table.RowCount(fact_order_process)),
        Check("duplicate order_id in process fact", 0, Dups(fact_order_process, {"order_id"})),
        Check("invoiced amount = source", List.Sum(INVOICES[Amount]), List.Sum(fact_order_process[invoice_amount])),
        Check("paid amount = source", List.Sum(payments[Amount]), List.Sum(fact_order_process[paid_amount])),
        Check("shipments kept", Table.RowCount(shipments), List.Sum(fact_order_process[shipment_count])),
        Check("inventory rows (24 x 12)", 288, Table.RowCount(fact_inventory)),
        Check("inventory: missing product", 0, Nulls(fact_inventory, "product_key")),
        Check("campaign spend = source", List.Sum(CAMPAIGN_LOG[Spend]), List.Sum(fact_campaign_spend[spend])),
        Check("campaigns", 6, Table.RowCount(dim_campaign)),
        Check("promotion rows", 30, Table.RowCount(fact_promotion_coverage)),
        Check("promotion: missing campaign", 0, Nulls(fact_promotion_coverage, "campaign_key")),
        Check("target months", Table.RowCount(sales_targets), Table.RowCount(fact_sales_targets))
    },
    Result = #table({"check", "expected", "actual", "status"}, Rows)
in
    Result
