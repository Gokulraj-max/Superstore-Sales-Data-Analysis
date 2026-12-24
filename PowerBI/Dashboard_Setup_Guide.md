# Power BI Dashboard Setup Guide (`Dashboard.pbix`)

Because `.pbix` is a proprietary Microsoft Power BI Desktop binary format, the safest and cleanest way to create `Dashboard.pbix` is to load these pre-built assets directly into Power BI Desktop (already installed on this PC) and save the file.

## Files Included in This Folder

| File | Purpose |
| :--- | :--- |
| `Power_Query_M_Code.pq` | Ready-to-paste Power Query M script loading `Superstore_SQL_Extract.csv` with proper types and helper columns (`shipping_days`, `order_year`, `discount_band`, `profit_status`) |
| `DAX_Measures.dax` | `DimDate` table + 18 formatted KPI, YoY time-intelligence, and discount-diagnostic DAX measures |
| `Superstore_Theme.json` | Executive Navy & Teal Power BI visual theme |

## 5-Minute Build Steps

1. **Open Power BI Desktop** → **Blank report**.
2. **Apply Theme:** *View → Themes → Browse for themes* → select `Superstore_Theme.json`.
3. **Load Data:**
   - *Home → Transform data → New Source → Blank Query*.
   - Open *Advanced Editor*, paste the contents of `Power_Query_M_Code.pq`, and rename the query to `Superstore_SQL_Extract`.
   - Click *Close & Apply*.
4. **Create Date Table & Measures:**
   - *Modeling → New table* → paste the `DimDate` formula from `DAX_Measures.dax`.
   - Right-click `DimDate` → *Mark as date table* → select `Date`.
   - In *Model view*, drag `DimDate[Date]` to `Superstore_SQL_Extract[order_date]` (one-to-many).
   - *Modeling → New table* → `_Measures = { 1 }` (hide the `Value` column) and add the DAX measures from `DAX_Measures.dax`.
   - Sort `discount_band` by `discount_band_sort` and `MonthName` by `MonthNum`.
5. **Recommended Two-Page Layout:**
   - **Page 1 — Executive Sales Overview** *(export screenshot as `Screenshots/Dashboard1.png`)*
     - **Top Row KPI Cards:** `Total Sales`, `Total Profit`, `Profit Margin %`, `Total Orders`, `Average Order Value`
     - **Left Main Visual:** Line & Clustered Column Chart — `DimDate[YearMonth]` vs `Total Sales` & `Total Profit`
     - **Right Visual:** Clustered Bar Chart — `category` vs `Total Sales` & `Total Profit`
     - **Bottom Left:** Donut Chart — `segment` vs `Total Sales`
     - **Bottom Right:** Filled Map or Bar Chart — `region` / `state_province` vs `Total Profit` (conditional color using `Profit Color`)
     - **Slicers:** `DimDate[Year]`, `region`, `category`, `segment`
   - **Page 2 — Profitability & Discount Diagnostics** *(export screenshot as `Screenshots/Dashboard2.png`)*
     - **Top Row KPI Cards:** `Loss-Making Line Items`, `Loss-Making Item %`, `Average Discount %`, `Profit (Discount > 20%)`, `Avg Shipping Days`
     - **Main Left Visual:** Clustered Bar Chart — `sub_category` vs `Total Profit` (conditional color using `Profit Color`)
     - **Main Right Visual:** Column Chart — `discount_band` vs `Total Profit` & `Profit Margin %`
     - **Bottom Left:** Matrix Table — `state_province` sorted ascending by `Total Profit` (highlighting Texas, Ohio, Pennsylvania, Illinois, North Carolina)
     - **Bottom Right:** Table — Top 10 `customer_name` by `Total Sales` alongside `Total Profit` and `Profit Margin %`
6. **Save:** *File → Save As* → `PowerBI/Dashboard.pbix`.
7. **Export Screenshots (when ready):** Save Page 1 and Page 2 as `Screenshots/Dashboard1.png` and `Screenshots/Dashboard2.png`.
