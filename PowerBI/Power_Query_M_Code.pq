// Power Query (M) Script for Power BI Desktop
// Transform Data -> New Source -> Blank Query -> Advanced Editor -> Paste this code
// Rename query to: Superstore_SQL_Extract
// Update the file path below if you move the repository.

let
    FilePath = "C:\Users\Gokul\Downloads\Project domain\Data_Analysis_Project\Dataset\Cleaned_Data\Superstore_SQL_Extract.csv",
    Source = Csv.Document(
        File.Contents(FilePath),
        [Delimiter = ",", Columns = 21, Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    TypedColumns = Table.TransformColumnTypes(
        PromotedHeaders,
        {
            {"row_id", Int64.Type},
            {"order_id", type text},
            {"order_date", type date},
            {"ship_date", type date},
            {"ship_mode", type text},
            {"customer_id", type text},
            {"customer_name", type text},
            {"segment", type text},
            {"country_region", type text},
            {"city", type text},
            {"state_province", type text},
            {"postal_code", type text},
            {"region", type text},
            {"product_id", type text},
            {"category", type text},
            {"sub_category", type text},
            {"product_name", type text},
            {"sales", type number},
            {"quantity", Int64.Type},
            {"discount", type number},
            {"profit", type number}
        },
        "en-US"
    ),
    AddedShippingDays = Table.AddColumn(
        TypedColumns,
        "shipping_days",
        each Duration.Days([ship_date] - [order_date]),
        Int64.Type
    ),
    AddedOrderYear = Table.AddColumn(
        AddedShippingDays,
        "order_year",
        each Date.Year([order_date]),
        Int64.Type
    ),
    AddedDiscountBand = Table.AddColumn(
        AddedOrderYear,
        "discount_band",
        each
            if [discount] = 0 then "0% (No Discount)"
            else if [discount] <= 0.2 then "1% - 20%"
            else if [discount] <= 0.4 then "21% - 40%"
            else "> 40%",
        type text
    ),
    AddedDiscountBandSort = Table.AddColumn(
        AddedDiscountBand,
        "discount_band_sort",
        each
            if [discount] = 0 then 1
            else if [discount] <= 0.2 then 2
            else if [discount] <= 0.4 then 3
            else 4,
        Int64.Type
    ),
    AddedProfitStatus = Table.AddColumn(
        AddedDiscountBandSort,
        "profit_status",
        each if [profit] >= 0 then "Profitable" else "Loss-Making",
        type text
    )
in
    AddedProfitStatus
