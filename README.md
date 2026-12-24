# Superstore Sales Data Analysis

![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-336791?logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Visualization-Power%20BI-F2C811?logo=powerbi&logoColor=black)
![Presentation](https://img.shields.io/badge/Documentation-16--Slide%20PPTX-D24726?logo=microsoftpowerpoint&logoColor=white)
![MySQL](https://img.shields.io/badge/Database-MySQL%208.0%2B-4479A1?logo=mysql&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

An end-to-end **Data Analytics** project analyzing four years of retail sales, profitability, discounting, shipping, and regional performance using the **Tableau Public Sample Superstore** dataset (`2023-01-03` to `2026-12-30`). The repository includes raw and cleaned datasets, complete **PostgreSQL 18** and **MySQL 8.0+** ETL & 13-query analytical scripts, a **Power BI** starter kit (Power Query M, DAX measures, executive theme, and 3-page build guide), and a 16-slide **PowerPoint** executive presentation with embedded charts.

---

## Table of Contents

- [Author Details](#author-details)
- [Project Overview](#project-overview)
- [Repository Structure](#repository-structure)
- [Dataset Overview & Data Dictionary](#dataset-overview--data-dictionary)
- [Data Pipeline & SQL Workflow](#data-pipeline--sql-workflow)
- [Key Performance Indicators & Findings](#key-performance-indicators--findings)
- [Business Recommendations](#business-recommendations)
- [Dashboard Preview](#dashboard-preview)
- [Tools & Technologies](#tools--technologies)
- [How to Reproduce](#how-to-reproduce)
- [Future Enhancements](#future-enhancements)
- [Acknowledgements & License](#acknowledgements--license)

---

## Author Details

| Field | Details |
| :--- | :--- |
| **Student Code** | AF05360504 |
| **Student Name** | GOVINDHARAJ V |
| **Training Organization** | ANUDIP FOUNDATION |
| **Course** | DATA ANALYTICS |
| **Project Name** | Superstore Sales Data Analysis |

---

## Project Overview

Retail organizations generate large volumes of transactional order data across regions, customer segments, and product lines, yet high revenue does not automatically guarantee profitability. This project transforms raw Superstore transactional records into an analysis-ready SQL extract, a suite of analytical queries, a Power BI reporting kit, and an executive slide deck to answer:

- How have **sales, orders, profit, and profit margins** evolved from **2023 to 2026**?
- Which **categories, sub-categories, and customer segments** drive the most revenue versus profit?
- Where are **negative profits** concentrated geographically and across product lines?
- How do **discount tiers** impact overall profitability and margin erosion?
- What **shipping modes** dominate order fulfillment, and what is average shipping lead time?

---

## Repository Structure

```text
Data_Analysis_Project/
├── Dataset/
│   ├── Raw_Data/
│   │   ├── Superstore.csv               # Raw UTF-8 export (10,194 records)
│   │   └── Superstore.xls               # Original Tableau Sample Superstore workbook
│   └── Cleaned_Data/
│       └── Superstore_SQL_Extract.csv   # Typed, standardized PostgreSQL view export
├── SQL/
│   ├── project_queries.sql              # PostgreSQL 18 ETL pipeline + 13 analytical queries
│   └── project_queries_mysql.sql        # MySQL 8.0+ compatible ETL + 13 analytical queries
├── PowerBI/
│   ├── Power_Query_M_Code.pq            # M script loading Superstore_SQL_Extract.csv
│   ├── DAX_Measures.dax                 # DimDate table + 18 KPI/time-intelligence measures
│   ├── Superstore_Theme.json            # Executive Navy & Teal Power BI theme
│   └── Dashboard_Setup_Guide.md         # 5-minute guide for the 3-page Dashboard.pbix
├── Documentation/
│   └── Project_Presentation.pptx        # 16-slide deck matching the full presentation flow
├── Screenshots/                         # Add Dashboard1.png & Dashboard2.png here
├── LICENSE                              # MIT License
└── README.md                            # Project documentation
```

> **Power BI Note:** Because `.pbix` is a proprietary Microsoft Power BI Desktop binary format, `PowerBI/` ships the complete ready-to-import M Query, DAX measures, custom theme, and step-by-step build guide so you can save `PowerBI/Dashboard.pbix` cleanly in Power BI Desktop.

---

## Dataset Overview & Data Dictionary

- **Source:** [Tableau Public Sample Data — Superstore](https://public.tableau.com/app/learn/sample-data) *(fictitious retail sales dataset for learning and demonstration)*
- **Granularity:** One row per order line item
- **Volume:** **10,194** line items | **21** columns | **5,111** unique orders
- **Coverage:** **804** customers | **1,862** product IDs (**1,849** unique product names) | **2** countries (**United States**, **Canada**) | **59** states/provinces | **616** city-state pairs
- **Date Range:** Order dates from **`2023-01-03`** to **`2026-12-30`**; Ship dates from **`2023-01-07`** to **`2027-01-05`**
- **Data Quality Checks (`Superstore_SQL_Extract.csv`):**
  - Missing / blank values: **0** across all 21 columns
  - Exact duplicate rows: **0** *(2 rows share identical attributes when excluding `row_id`)*
  - Raw CSV encoding note: `Superstore.csv` begins with a UTF-8 BOM (`\ufeff`) on the `Row ID` header

### Data Dictionary

| Raw CSV Header | SQL Column (`superstore_analysis`) | Data Type | Description |
| :--- | :--- | :--- | :--- |
| `Row ID` | `row_id` | `INTEGER` | Unique sequential row identifier |
| `Order ID` | `order_id` | `TEXT` | Unique customer order identifier |
| `Order Date` | `order_date` | `DATE` | Date the order was placed (parsed from `DD/MM/YYYY` to ISO `YYYY-MM-DD`) |
| `Ship Date` | `ship_date` | `DATE` | Date the order was shipped (parsed from `DD/MM/YYYY` to ISO `YYYY-MM-DD`) |
| `Ship Mode` | `ship_mode` | `TEXT` | Shipping tier (`Standard Class`, `Second Class`, `First Class`, `Same Day`) |
| `Customer ID` | `customer_id` | `TEXT` | Unique customer identifier |
| `Customer Name` | `customer_name` | `TEXT` | Customer full name |
| `Segment` | `segment` | `TEXT` | Customer segment (`Consumer`, `Corporate`, `Home Office`) |
| `Country/Region` | `country_region` | `TEXT` | Country (`United States`, `Canada`) |
| `City` | `city` | `TEXT` | Destination city |
| `State/Province` | `state_province` | `TEXT` | Destination state or province |
| `Postal Code` | `postal_code` | `TEXT` | Destination postal/ZIP code (kept as text to preserve leading zeros) |
| `Region` | `region` | `TEXT` | Geographic region (`Central`, `East`, `South`, `West`) |
| `Product ID` | `product_id` | `TEXT` | Unique product SKU identifier |
| `Category` | `category` | `TEXT` | Product category (`Furniture`, `Office Supplies`, `Technology`) |
| `Sub-Category` | `sub_category` | `TEXT` | Product sub-category (17 distinct sub-categories) |
| `Product Name` | `product_name` | `TEXT` | Product title/description |
| `Sales` | `sales` | `NUMERIC` | Gross sales revenue for the line item (USD) |
| `Quantity` | `quantity` | `INTEGER` | Number of units sold |
| `Discount` | `discount` | `NUMERIC` | Fractional discount applied (`0` to `0.8`, i.e., 0%–80%) |
| `Profit` | `profit` | `NUMERIC` | Net profit or loss for the line item (USD) |

---

## Data Pipeline & SQL Workflow

Data ingestion, standardization, extraction, and exploratory analysis are automated in [`SQL/project_queries.sql`](SQL/project_queries.sql) (PostgreSQL 18 / `psql`) and mirrored for MySQL users in [`SQL/project_queries_mysql.sql`](SQL/project_queries_mysql.sql) (MySQL 8.0+):

```mermaid
flowchart LR
    A["Superstore.xls<br/>(Raw Workbook)"] --> B["Superstore.csv<br/>(UTF-8 Export)"]
    B --> C["PostgreSQL Table<br/>superstore_raw (TEXT)"]
    C --> D["PostgreSQL View<br/>superstore_analysis (Typed)"]
    D --> E["Superstore_SQL_Extract.csv<br/>(Cleaned Output)"]
    E --> F["Power BI<br/>Dashboard.pbix"]
```

### Script Sections

1. **ETL Pipeline:** Creates `superstore_raw` (`TEXT` staging), loads `Superstore.csv` via `\copy`, builds the typed `superstore_analysis` view (`snake_case` columns, `to_date(..., 'DD/MM/YYYY')`, `INTEGER`/`NUMERIC` casting), and exports `Superstore_SQL_Extract.csv`.
2. **13 Analytical SQL Queries (`Q1`–`Q13`):**
   - `Q1`–`Q2`: Data profiling, duplicate detection, and executive KPI summary
   - `Q3`–`Q4`: Yearly YoY growth (`LAG` window function) and monthly seasonality
   - `Q5`–`Q6`: Category revenue/profit contribution and sub-category profitability
   - `Q7`–`Q9`: Regional margins, top/bottom 10 states, and customer segment breakdown
   - `Q10`–`Q11`: Discount-band profitability (`CASE` bucketing) and shipping lead times
   - `Q12`–`Q13`: Customer sales vs. profit `RANK()` and top/bottom 10 products

---

## Key Performance Indicators & Findings

All metrics below are computed directly from [`Dataset/Cleaned_Data/Superstore_SQL_Extract.csv`](Dataset/Cleaned_Data/Superstore_SQL_Extract.csv) (`10,194` rows).

### Headline KPIs

| Metric | Value |
| :--- | ---: |
| **Total Sales** | $2,326,534.35 |
| **Total Profit** | $292,296.81 |
| **Overall Profit Margin** | 12.56% |
| **Total Orders** | 5,111 |
| **Total Units Sold** | 38,654 |
| **Average Order Value (AOV)** | $455.20 |
| **Average Line-Item Discount** | 15.54% |
| **Loss-Making Line Items** | 1,901 (18.6%) |

### Yearly Performance Trend (2023–2026)

| Year | Line Items | Orders | Units Sold | Sales | Profit | Margin |
| :---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **2023** | 2,051 | 995 | 7,813 | $494,040.21 | $51,684.30 | 10.46% |
| **2024** | 2,130 | 1,053 | 8,086 | $472,993.03 | $62,020.97 | 13.11% |
| **2025** | 2,634 | 1,340 | 10,018 | $613,933.58 | $82,665.20 | 13.46% |
| **2026** | 3,379 | 1,723 | 12,737 | $745,567.53 | $95,926.35 | 12.87% |

- Orders grew **73.2%** (`995` → `1,723`), sales grew **50.9%**, and profit grew **85.6%** from 2023 to 2026.

### Category Performance

| Category | Line Items | Units Sold | Sales | % of Sales | Profit | % of Profit | Margin |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Technology** | 1,865 | 7,017 | $839,893.28 | 36.1% | $146,543.38 | 50.1% | 17.45% |
| **Office Supplies** | 6,128 | 23,268 | $731,893.31 | 31.5% | $126,023.44 | 43.1% | 17.22% |
| **Furniture** | 2,201 | 8,369 | $754,747.76 | 32.4% | $19,730.00 | 6.7% | 2.61% |

### Regional & Customer Segment Breakdown

| Region | Line Items | Sales | % of Sales | Profit | % of Profit | Margin |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| **West** | 3,253 | $739,813.61 | 31.8% | $110,798.82 | 37.9% | 14.98% |
| **East** | 2,986 | $691,828.17 | 29.7% | $94,883.26 | 32.5% | 13.71% |
| **Central** | 2,335 | $503,170.67 | 21.6% | $39,865.31 | 13.6% | 7.92% |
| **South** | 1,620 | $391,721.91 | 16.8% | $46,749.43 | 16.0% | 11.93% |

| Segment | Line Items | Sales | % of Sales | Profit | % of Profit | Margin |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| **Consumer** | 5,281 | $1,170,659.79 | 50.3% | $136,371.45 | 46.7% | 11.65% |
| **Corporate** | 3,090 | $715,806.13 | 30.8% | $94,249.64 | 32.2% | 13.17% |
| **Home Office** | 1,823 | $440,068.43 | 18.9% | $61,675.73 | 21.1% | 14.02% |

### Shipping Mode Distribution & Lead Time

| Ship Mode | Line Items | % of Rows | Avg Lead Time | Sales | Profit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| **Standard Class** | 6,120 | 60.0% | 5.00 days | $1,378,840.55 | $168,161.21 |
| **Second Class** | 1,979 | 19.4% | 3.24 days | $466,671.11 | $58,962.13 |
| **First Class** | 1,548 | 15.2% | 2.18 days | $351,750.74 | $49,012.72 |
| **Same Day** | 547 | 5.4% | 0.04 days | $129,271.96 | $16,160.75 |

### Discount Impact on Profitability

| Discount Band | Line Items | Sales | Profit | Profit Margin |
| :--- | ---: | ---: | ---: | ---: |
| **0% (No Discount)** | 4,925 | $1,105,323.79 | $326,718.59 | **29.56%** |
| **1% – 20%** | 3,854 | $856,450.41 | $101,598.91 | **11.86%** |
| **21% – 40%** | 464 | $235,465.28 | -$35,990.96 | **-15.29%** |
| **> 40%** | 951 | $129,294.87 | -$100,029.73 | **-77.37%** |

- Transactions discounted **above 20%** account for **13.9%** of line items (`1,415` rows) yet generate **-$136,020.69** in cumulative losses.

### Sub-Category & Geographic Highlights

- **Most Profitable Sub-Categories:** Copiers ($56,093.94, 37.21% margin), Phones ($45,050.83, 13.58%), Accessories ($41,936.64, 25.05%), Paper ($34,511.51, 43.39%), Binders ($31,426.10, 15.16%).
- **Loss-Making Sub-Categories:** Tables (-$17,753.21, -8.53% margin), Bookcases (-$3,632.07, -3.15%), Supplies (-$1,171.39, -2.51%).
- **Top States by Sales:** California ($457,687.63 / $76,381.39 profit), New York ($310,876.27 / $74,038.55), Texas ($170,188.05 / -$25,729.36), Washington ($138,641.27 / $33,402.65), Pennsylvania ($116,511.91 / -$15,559.96).
- **Largest State Losses:** Texas (-$25,729.36), Ohio (-$16,971.38), Pennsylvania (-$15,559.96), Illinois (-$12,607.89), North Carolina (-$7,490.91).
- **Top Customer by Sales vs. Loss:** Sean Miller (`SM-20320`) generated the highest sales ($25,043.05) yet resulted in a net loss (-$1,980.74).

---

## Business Recommendations

1. **Cap Discounts Above 20%:** Introduce approval thresholds for discounts exceeding 20% to curb **-$136K** in erosion and replace blanket markdowns with bundle incentives.
2. **Reprice Loss-Making Sub-Categories:** Audit vendor costs, freight, and markdown rules for **Tables** (-$17.8K), **Bookcases** (-$3.6K), and **Supplies** (-$1.2K).
3. **Prioritize Profit Recovery in High-Loss States:** Investigate pricing, fulfillment costs, and discounting in **Texas, Ohio, Pennsylvania, Illinois, and North Carolina**, especially in the **Central** region (7.92% margin vs. 14.98% in West).
4. **Scale High-Margin Growth Engines:** Expand cross-selling around **Copiers, Accessories, Paper, Labels, and Envelopes**, and nurture **Home Office** (14.02% margin) and **Corporate** accounts.
5. **Shift Reporting Toward Profit-Based KPIs:** Track customer and account performance on **net profit and gross margin** rather than revenue alone.

---

## Dashboard Preview

Add your exported Power BI screenshots into `Screenshots/` using the filenames below to render them on GitHub:

### Dashboard Page 1 — Overview
![Dashboard Page 1](Screenshots/Dashboard1.png)

### Dashboard Page 2 — Store Information
![Dashboard Page 2](Screenshots/Dashboard2.png)

### Dashboard Page 3 — Discount & Profitability Diagnostics
![Dashboard Page 3](Screenshots/Dashboard3.png)

---

## Tools & Technologies

- **Database & ETL:** PostgreSQL 18 (`psql`) & MySQL 8.0+, SQL (`CREATE TABLE`, `CREATE VIEW`, `\copy` / `LOAD DATA LOCAL INFILE`, window functions, CTEs)
- **Data Formats:** Excel (`.xls`), UTF-8 CSV (`.csv`)
- **BI & Visualization:** Microsoft Power BI Desktop, Power Query (M), DAX, custom JSON theme
- **Presentation & Charts:** Python (`pandas`, `matplotlib`, `python-pptx`), PowerPoint (`.pptx`)
- **Version Control & Docs:** Git, GitHub, Markdown

---

## How to Reproduce

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Gokulraj-max/Superstore-Sales-Data-Analysis.git
   cd Superstore-Sales-Data-Analysis
   ```
2. **Run the PostgreSQL ETL & queries:**
   - Create a database: `createdb superstore_db`
   - Update the two `\copy` paths inside [`SQL/project_queries.sql`](SQL/project_queries.sql) to match your local folder.
   - Execute: `psql -d superstore_db -f SQL/project_queries.sql`
3. **Build the Power BI Dashboard:**
   - Follow [`PowerBI/Dashboard_Setup_Guide.md`](PowerBI/Dashboard_Setup_Guide.md) using `Power_Query_M_Code.pq`, `DAX_Measures.dax`, and `Superstore_Theme.json`, then save as `PowerBI/Dashboard.pbix`.
4. **View the Executive Presentation:**
   - Open [`Documentation/Project_Presentation.pptx`](Documentation/Project_Presentation.pptx) (16 slides following the full presentation flow with embedded charts).

---

## Future Enhancements

- Deduplicate the 2 records sharing identical attributes (excluding `row_id`) and inspect additional sheets inside `Superstore.xls`.
- Publish `Dashboard.pbix` to Power BI Service and embed a live link.
- Add RFM customer segmentation and monthly sales forecasting.

---

## Acknowledgements & License

- **Dataset Source:** [Tableau Public Sample Data — Superstore](https://public.tableau.com/app/learn/sample-data) (fictitious data provided for educational and analytical practice).
- **License:** Released under the [MIT License](LICENSE).
