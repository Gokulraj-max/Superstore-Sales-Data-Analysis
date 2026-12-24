-- =============================================================================
-- Superstore Sales Data Analysis - MySQL 8.0+ ETL & Analytical Queries
-- Author        : GOVINDHARAJ V (Student Code: AF05360504)
-- Organization  : ANUDIP FOUNDATION | Course: DATA ANALYTICS
-- Source Data   : Tableau Public Sample Superstore (fictitious sample data)
--                 https://public.tableau.com/app/learn/sample-data
-- Database      : MySQL 8.0+ (also see project_queries.sql for PostgreSQL 18)
-- =============================================================================

CREATE DATABASE IF NOT EXISTS superstore_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE superstore_db;

-- -----------------------------------------------------------------------------
-- SECTION 1: ETL PIPELINE (Raw Staging Table -> Typed View)
-- -----------------------------------------------------------------------------
-- NOTE: Enable local_infile if needed:
--       mysql --local-infile=1 -u root -p
--       SET GLOBAL local_infile = 1;
-- NOTE: Update the file path below to match your local Superstore.csv location.

DROP VIEW IF EXISTS superstore_analysis;
DROP TABLE IF EXISTS superstore_raw;

CREATE TABLE superstore_raw (
    row_id         TEXT,
    order_id       TEXT,
    order_date     TEXT,
    ship_date      TEXT,
    ship_mode      TEXT,
    customer_id    TEXT,
    customer_name  TEXT,
    segment        TEXT,
    country_region TEXT,
    city           TEXT,
    state_province TEXT,
    postal_code    TEXT,
    region         TEXT,
    product_id     TEXT,
    category       TEXT,
    sub_category   TEXT,
    product_name   TEXT,
    sales          TEXT,
    quantity       TEXT,
    discount       TEXT,
    profit         TEXT
);

LOAD DATA LOCAL INFILE 'C:/Users/Gokul/Downloads/Project domain/Data_Analysis_Project/Dataset/Raw_Data/Superstore.csv'
INTO TABLE superstore_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

CREATE VIEW superstore_analysis AS
SELECT
    CAST(TRIM(row_id) AS UNSIGNED)          AS row_id,
    order_id,
    STR_TO_DATE(order_date, '%d/%m/%Y')     AS order_date,
    STR_TO_DATE(ship_date, '%d/%m/%Y')      AS ship_date,
    ship_mode,
    customer_id,
    customer_name,
    segment,
    country_region,
    city,
    state_province,
    postal_code,
    region,
    product_id,
    category,
    sub_category,
    product_name,
    CAST(sales AS DECIMAL(12, 4))           AS sales,
    CAST(quantity AS UNSIGNED)              AS quantity,
    CAST(discount AS DECIMAL(6, 4))         AS discount,
    CAST(profit AS DECIMAL(12, 4))          AS profit
FROM superstore_raw;


-- -----------------------------------------------------------------------------
-- SECTION 2: DATA QUALITY & PROFILING
-- -----------------------------------------------------------------------------

-- Q1. Dataset overview & completeness check
SELECT
    COUNT(*)                                           AS total_rows,
    COUNT(DISTINCT order_id)                           AS unique_orders,
    COUNT(DISTINCT customer_id)                        AS unique_customers,
    COUNT(DISTINCT product_id)                         AS unique_product_ids,
    COUNT(DISTINCT product_name)                       AS unique_product_names,
    COUNT(DISTINCT country_region)                     AS countries,
    COUNT(DISTINCT state_province)                     AS states_provinces,
    MIN(order_date)                                    AS min_order_date,
    MAX(order_date)                                    AS max_order_date,
    MIN(ship_date)                                     AS min_ship_date,
    MAX(ship_date)                                     AS max_ship_date,
    SUM(CASE WHEN sales IS NULL THEN 1 ELSE 0 END)     AS null_sales_rows,
    SUM(CASE WHEN profit IS NULL THEN 1 ELSE 0 END)    AS null_profit_rows
FROM superstore_analysis;

-- Q1b. Potential duplicate line items (ignoring row_id)
SELECT
    order_id, product_id, customer_id, order_date, sales, quantity, discount, profit,
    COUNT(*) AS occurrence_count
FROM superstore_analysis
GROUP BY order_id, product_id, customer_id, order_date, sales, quantity, discount, profit
HAVING COUNT(*) > 1;


-- -----------------------------------------------------------------------------
-- SECTION 3: EXECUTIVE KPI SUMMARY
-- -----------------------------------------------------------------------------

-- Q2. Headline business KPIs
SELECT
    ROUND(SUM(sales), 2)                                                  AS total_sales,
    ROUND(SUM(profit), 2)                                                 AS total_profit,
    ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)                 AS profit_margin_pct,
    COUNT(DISTINCT order_id)                                              AS total_orders,
    SUM(quantity)                                                         AS total_units_sold,
    ROUND(SUM(sales) / NULLIF(COUNT(DISTINCT order_id), 0), 2)            AS avg_order_value,
    ROUND(100.0 * AVG(discount), 2)                                       AS avg_discount_pct,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END)                           AS loss_making_items,
    ROUND(100.0 * SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS loss_item_pct
FROM superstore_analysis;


-- -----------------------------------------------------------------------------
-- SECTION 4: TIME-SERIES TRENDS
-- -----------------------------------------------------------------------------

-- Q3. Yearly performance & YoY growth (MySQL 8.0+ LAG window function)
WITH yearly AS (
    SELECT
        YEAR(order_date)                                        AS order_year,
        COUNT(*)                                                AS line_items,
        COUNT(DISTINCT order_id)                                AS orders,
        SUM(quantity)                                           AS units_sold,
        ROUND(SUM(sales), 2)                                    AS sales,
        ROUND(SUM(profit), 2)                                   AS profit,
        ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)   AS margin_pct
    FROM superstore_analysis
    GROUP BY YEAR(order_date)
)
SELECT
    order_year,
    line_items,
    orders,
    units_sold,
    sales,
    ROUND(100.0 * (sales - LAG(sales) OVER (ORDER BY order_year))
          / NULLIF(LAG(sales) OVER (ORDER BY order_year), 0), 2)  AS yoy_sales_growth_pct,
    profit,
    ROUND(100.0 * (profit - LAG(profit) OVER (ORDER BY order_year))
          / NULLIF(LAG(profit) OVER (ORDER BY order_year), 0), 2) AS yoy_profit_growth_pct,
    margin_pct
FROM yearly
ORDER BY order_year;

-- Q4. Monthly sales & profit trend
SELECT
    DATE_FORMAT(order_date, '%Y-%m-01')                     AS order_month,
    COUNT(DISTINCT order_id)                                AS orders,
    ROUND(SUM(sales), 2)                                    AS sales,
    ROUND(SUM(profit), 2)                                   AS profit,
    ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)   AS margin_pct
FROM superstore_analysis
GROUP BY DATE_FORMAT(order_date, '%Y-%m-01')
ORDER BY order_month;


-- -----------------------------------------------------------------------------
-- SECTION 5: PRODUCT & CATEGORY PERFORMANCE
-- -----------------------------------------------------------------------------

-- Q5. Category performance & contribution share
SELECT
    category,
    COUNT(*)                                                      AS line_items,
    SUM(quantity)                                                 AS units_sold,
    ROUND(SUM(sales), 2)                                          AS sales,
    ROUND(100.0 * SUM(sales) / SUM(SUM(sales)) OVER (), 2)        AS pct_of_sales,
    ROUND(SUM(profit), 2)                                         AS profit,
    ROUND(100.0 * SUM(profit) / SUM(SUM(profit)) OVER (), 2)      AS pct_of_profit,
    ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)         AS margin_pct
FROM superstore_analysis
GROUP BY category
ORDER BY profit DESC;

-- Q6. Sub-category profitability & average discount
SELECT
    category,
    sub_category,
    COUNT(*)                                                      AS line_items,
    ROUND(SUM(sales), 2)                                          AS sales,
    ROUND(SUM(profit), 2)                                         AS profit,
    ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)         AS margin_pct,
    ROUND(100.0 * AVG(discount), 2)                               AS avg_discount_pct
FROM superstore_analysis
GROUP BY category, sub_category
ORDER BY profit DESC;


-- -----------------------------------------------------------------------------
-- SECTION 6: GEOGRAPHY (STORE MARKETS) & SEGMENT ANALYSIS
-- -----------------------------------------------------------------------------

-- Q7. Regional sales, profit & margin
SELECT
    region,
    COUNT(*)                                                      AS line_items,
    COUNT(DISTINCT order_id)                                      AS orders,
    ROUND(SUM(sales), 2)                                          AS sales,
    ROUND(100.0 * SUM(sales) / SUM(SUM(sales)) OVER (), 2)        AS pct_of_sales,
    ROUND(SUM(profit), 2)                                         AS profit,
    ROUND(100.0 * SUM(profit) / SUM(SUM(profit)) OVER (), 2)      AS pct_of_profit,
    ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)         AS margin_pct
FROM superstore_analysis
GROUP BY region
ORDER BY profit DESC;

-- Q8a. Top 10 states/provinces by profit
SELECT
    country_region,
    state_province,
    COUNT(DISTINCT order_id)                                      AS orders,
    ROUND(SUM(sales), 2)                                          AS sales,
    ROUND(SUM(profit), 2)                                         AS profit,
    ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)         AS margin_pct
FROM superstore_analysis
GROUP BY country_region, state_province
ORDER BY profit DESC
LIMIT 10;

-- Q8b. Bottom 10 states/provinces by profit (profit leakage hotspots)
SELECT
    country_region,
    state_province,
    COUNT(DISTINCT order_id)                                      AS orders,
    ROUND(SUM(sales), 2)                                          AS sales,
    ROUND(SUM(profit), 2)                                         AS profit,
    ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)         AS margin_pct,
    ROUND(100.0 * AVG(discount), 2)                               AS avg_discount_pct
FROM superstore_analysis
GROUP BY country_region, state_province
ORDER BY profit ASC
LIMIT 10;

-- Q9. Customer segment performance
SELECT
    segment,
    COUNT(DISTINCT customer_id)                                   AS unique_customers,
    COUNT(DISTINCT order_id)                                      AS orders,
    ROUND(SUM(sales), 2)                                          AS sales,
    ROUND(SUM(profit), 2)                                         AS profit,
    ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)         AS margin_pct
FROM superstore_analysis
GROUP BY segment
ORDER BY sales DESC;


-- -----------------------------------------------------------------------------
-- SECTION 7: DISCOUNT IMPACT & SHIPPING OPERATIONS
-- -----------------------------------------------------------------------------

-- Q10. Discount band impact on profitability
WITH banded AS (
    SELECT
        CASE
            WHEN discount = 0                        THEN '0% (No Discount)'
            WHEN discount > 0 AND discount <= 0.2    THEN '1% - 20%'
            WHEN discount > 0.2 AND discount <= 0.4  THEN '21% - 40%'
            ELSE '> 40%'
        END AS discount_band,
        CASE
            WHEN discount = 0                        THEN 1
            WHEN discount > 0 AND discount <= 0.2    THEN 2
            WHEN discount > 0.2 AND discount <= 0.4  THEN 3
            ELSE 4
        END AS sort_order,
        sales,
        profit
    FROM superstore_analysis
)
SELECT
    discount_band,
    COUNT(*)                                                      AS line_items,
    ROUND(SUM(sales), 2)                                          AS sales,
    ROUND(SUM(profit), 2)                                         AS profit,
    ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)         AS margin_pct
FROM banded
GROUP BY discount_band, sort_order
ORDER BY sort_order;

-- Q11. Shipping mode mix & average fulfillment lead time (days)
SELECT
    ship_mode,
    COUNT(*)                                                      AS line_items,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)            AS share_pct,
    ROUND(AVG(DATEDIFF(ship_date, order_date)), 2)                AS avg_ship_days,
    ROUND(SUM(sales), 2)                                          AS sales,
    ROUND(SUM(profit), 2)                                         AS profit
FROM superstore_analysis
GROUP BY ship_mode
ORDER BY line_items DESC;


-- -----------------------------------------------------------------------------
-- SECTION 8: CUSTOMER & PRODUCT RANKINGS
-- -----------------------------------------------------------------------------

-- Q12. Top 10 customers by sales (comparing profit rank)
WITH cust AS (
    SELECT
        customer_id,
        customer_name,
        segment,
        COUNT(DISTINCT order_id)                                  AS orders,
        ROUND(SUM(sales), 2)                                      AS sales,
        ROUND(SUM(profit), 2)                                     AS profit,
        ROUND(100.0 * SUM(profit) / NULLIF(SUM(sales), 0), 2)     AS margin_pct
    FROM superstore_analysis
    GROUP BY customer_id, customer_name, segment
)
SELECT
    RANK() OVER (ORDER BY sales DESC)                             AS sales_rank,
    RANK() OVER (ORDER BY profit DESC)                            AS profit_rank,
    customer_id,
    customer_name,
    segment,
    orders,
    sales,
    profit,
    margin_pct
FROM cust
ORDER BY sales DESC
LIMIT 10;

-- Q13a. Top 10 products by profit
SELECT
    product_id,
    product_name,
    category,
    sub_category,
    SUM(quantity)                                                 AS units_sold,
    ROUND(SUM(sales), 2)                                          AS sales,
    ROUND(SUM(profit), 2)                                         AS profit
FROM superstore_analysis
GROUP BY product_id, product_name, category, sub_category
ORDER BY profit DESC
LIMIT 10;

-- Q13b. Bottom 10 products by profit (largest losses)
SELECT
    product_id,
    product_name,
    category,
    sub_category,
    SUM(quantity)                                                 AS units_sold,
    ROUND(SUM(sales), 2)                                          AS sales,
    ROUND(SUM(profit), 2)                                         AS profit,
    ROUND(100.0 * AVG(discount), 2)                               AS avg_discount_pct
FROM superstore_analysis
GROUP BY product_id, product_name, category, sub_category
ORDER BY profit ASC
LIMIT 10;
