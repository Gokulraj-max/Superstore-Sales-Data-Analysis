# Power BI Dashboard Setup Guide (`Dashboard.pbix`) — 3-Page Layout

Because `.pbix` is a proprietary Microsoft Power BI Desktop binary format, the safest and cleanest way to build `Dashboard.pbix` is to load these pre-built assets into **Power BI Desktop** (already installed on this PC) and save the file.

## Files Included in This Folder

| File | Purpose |
| :--- | :--- |
| `Power_Query_M_Code.pq` | Ready-to-paste Power Query M script loading `Superstore_SQL_Extract.csv` with strict types and derived columns (`shipping_days`, `order_year`, `discount_band`, `discount_band_sort`, `profit_status`) |
| `DAX_Measures.dax` | `DimDate` table + 18 formatted KPI, YoY time-intelligence, and discount-diagnostic DAX measures |
| `Superstore_Theme.json` | Executive Navy & Teal Power BI visual theme |

## 5-Minute Build Steps

1. **Open Power BI Desktop** → **Blank report**.
2. **Apply Theme:** *View → Themes → Browse for themes* → select `Superstore_Theme.json`.
3. **Load & Clean Data (Power Query Editor):**
   - *Home → Transform data → New Source → Blank Query*.
   - Open *Advanced Editor*, paste `Power_Query_M_Code.pq`, and rename the query to `Superstore_SQL_Extract`.
   - Confirm types (`order_date` & `ship_date` as Date, `postal_code` as Text, `sales`/`discount`/`profit` as Decimal, `quantity` as Whole Number).
   - Click **Close & Apply**.
4. **Create Date Table, Relationship & DAX Measures:**
   - *Modeling → New table* → paste the `DimDate` formula from `DAX_Measures.dax`.
   - Right-click `DimDate` → *Mark as date table* → select `Date`.
   - In *Model view*, drag `DimDate[Date]` to `Superstore_SQL_Extract[order_date]` (`1:*` relationship).
   - *Modeling → New table* → `_Measures = { 1 }` (hide the `Value` column) and add all measures from `DAX_Measures.dax`.
   - Set **Sort by Column**: `discount_band` → `discount_band_sort`; `MonthName` → `MonthNum`.

---

## 3-Page Report Layout (Matches Presentation Flow)

### Navigation Menu (All 3 Pages)
Insert a **Page Navigator** (*Insert → Buttons → Navigator → Page navigator*) along the top or left rail so viewers can switch cleanly between **Overview**, **Store Information**, and **Discount & Profitability**.

---

### Page 1 — Overview
- **5 Important Measures (KPI Cards):**
  1. `Total Sales` ($2,326,534.35)
  2. `Total Profit` ($292,296.81)
  3. `Profit Margin %` (12.56%)
  4. `Total Orders` (5,111)
  5. `Average Order Value` ($455.20)
- **2 Core Visualizations:**
  1. **Line & Clustered Column Chart:** `DimDate[YearMonth]` (or `Year`) vs. `Total Sales` & `Total Profit` (with `Profit Margin %` line)
  2. **Clustered Bar Chart:** `category` vs. `Total Sales` & `Total Profit`
- **Slicers:** `DimDate[Year]`, `region`, `category`, `segment`
- **Key Insights to Highlight:**
  - Orders rose **+73.2%**, sales **+50.9%**, and profit **+85.6%** from 2023 to 2026.
  - **Technology** drives **50.14%** of total profit (`17.45%` margin), while **Furniture** generates **32.44%** of sales but only **6.75%** of profit (`2.61%` margin).

---

### Page 2 — Store Information *(Regional, State & City Markets)*
> *Note: The Superstore dataset represents geographic market locations (`region` → `state_province` → `city`) rather than physical store IDs.*
- **Store / Market Details (KPIs & Matrix):**
  - `Countries` (2: US & Canada), `States/Provinces` (59), `Cities` (616 city-state pairs), `Total Orders` (5,111), `Avg Shipping Days`
  - **Detail Matrix:** `region` → `state_province` → `city` with `Total Orders`, `Total Sales`, `Total Profit`, `Profit Margin %`
- **Visualizations:**
  - **Clustered Column Chart:** `region` vs. `Total Profit` & `Profit Margin %`
  - **Filled Map / Horizontal Bar Chart:** `state_province` vs. `Total Profit` (conditional color via `Profit Color`)
  - **Horizontal Bar Chart:** `ship_mode` vs. `Line Items` & `Avg Shipping Days`
- **Key Insights to Highlight:**
  - **West** ($110.8K, `14.98%`) and **East** ($94.9K, `13.71%`) generate **70.37%** of total profit; **Central** lags at `7.92%`.
  - Top states: **California** (+$76.4K), **New York** (+$74.0K), **Washington** (+$33.4K). Loss hotspots: **Texas** (-$25.7K), **Ohio** (-$17.0K), **Pennsylvania** (-$15.6K), **Illinois** (-$12.6K).
  - **Standard Class** fulfills `60.04%` of line items (`5.00` avg days); **Same Day** covers `5.37%` (`0.04` avg days).

---

### Page 3 — Discount, Product & Customer Profitability Diagnostics
- **Purpose:** Identify *why* **1,901 line items (18.65%)** are unprofitable by dissecting discount tiers, product sub-categories, and top/bottom customers.
- **KPI Cards:** `Loss-Making Line Items`, `Loss-Making Item %`, `Average Discount %`, `Profit (Discount > 20%)`
- **Visualizations:**
  - **Column Chart:** `discount_band` vs. `Total Profit` & `Profit Margin %` (conditional color via `Profit Color`)
  - **Diverging Bar Chart:** `sub_category` (all 17) vs. `Total Profit`
  - **Table:** Top 10 `customer_name` by `Total Sales` showing `Total Profit` & `Profit Margin %`
- **Filters / Slicers:** `discount_band`, `profit_status`, `category`, `DimDate[Year]`
- **Key Insights to Highlight:**
  - Discounts **above 20%** (`13.9%` of rows) cause **-$136,020.69** in combined losses (`-15.29%` at 21%–40%, `-77.37%` above 40%).
  - Top sub-categories: **Copiers** (+$56.1K, `37.21%`), **Phones** (+$45.1K), **Accessories** (+$41.9K), **Paper** (+$34.5K, `43.39%`). Loss-makers: **Tables** (-$17.8K), **Bookcases** (-$3.6K), **Supplies** (-$1.2K).
  - Top-revenue customer **Sean Miller (`SM-20320`)** has **$25,043.05** in sales but **-$1,980.74** in profit (`#797` profit rank).

---

## Saving & Exporting Screenshots

1. *File → Save As* → `PowerBI/Dashboard.pbix`.
2. Export each page screenshot as PNG into `Screenshots/` (`Dashboard1.png`, `Dashboard2.png`, and optionally `Dashboard3.png`).
