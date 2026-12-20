
/*
================================================================================
PROJECT:        Advanced SQL Business Analysis
SCRIPT:         01_database_exploration.sql
DATABASE:       DataWarehouse
SCHEMA:         gold

================================================================================
SCRIPT DESCRIPTION
================================================================================

This script performs initial exploration of the DataWarehouse database.

It examines the available tables, inspects sample records, reviews table
structures, establishes the dataset's date coverage, and calculates key
database-level metrics.

The exploration provides an understanding of the available data and its
structure before proceeding with detailed business analysis.

================================================================================
OVERALL PURPOSE
================================================================================

To understand the structure, contents, coverage, and general characteristics
of the DataWarehouse database.

================================================================================
BUSINESS QUESTIONS ANSWERED
================================================================================

1. What tables are available in the Gold schema?
2. What information is stored in each table?
3. What does the dataset look like?
4. How many customers, products, and sales records are available?
5. What period does the sales dataset cover?
6. What is the total revenue and quantity sold?
7. What is the average selling price and average order value?

================================================================================
METHODOLOGY
================================================================================

1. Inspect the database tables and their structures.
2. Retrieve sample records from the dimension and fact tables.
3. Examine the dataset's date coverage.
4. Calculate key database-level metrics.
5. Establish a general understanding of the available data.

================================================================================
*/


/*
================================================================================
SECTION 1: DATABASE SELECTION
================================================================================

PURPOSE:
    Set DataWarehouse as the active database for the exploration process.

================================================================================
*/

USE DataWarehouse;
GO


/*
================================================================================
SECTION 2: DATABASE STRUCTURE EXPLORATION
================================================================================

BUSINESS QUESTION:
    What tables and columns are available in the Gold schema?

PURPOSE:
    Identify the available tables and examine their column structures and
    data types.

================================================================================
*/

-- STEP 1: Identify available tables in the Gold schema

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'gold'
    AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


-- STEP 2: Examine the columns and data types of the available tables

SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'gold'
ORDER BY
    TABLE_NAME,
    ORDINAL_POSITION;


/*
================================================================================
SECTION 3: DATA EXPLORATION
================================================================================

BUSINESS QUESTION:
    What does the available data look like?

PURPOSE:
    Inspect sample records from the customer, product, and sales tables
    to understand the information stored in each table.

================================================================================
*/

-- STEP 1: Inspect customer records

SELECT TOP 10 *
FROM gold.dim_customers;


-- STEP 2: Inspect product records

SELECT TOP 10 *
FROM gold.dim_products;


-- STEP 3: Inspect sales transaction records

SELECT TOP 10 *
FROM gold.fact_sales;


/*
================================================================================
SECTION 4: DATASET COVERAGE
================================================================================

BUSINESS QUESTION:
    What period does the sales dataset cover?

PURPOSE:
    Identify the earliest and latest sales transaction dates to establish
    the temporal coverage of the dataset.

================================================================================
*/

SELECT
    MIN(order_date) AS FirstOrderDate,
    MAX(order_date) AS LastOrderDate
FROM gold.fact_sales;


/*
================================================================================
SECTION 5: DATABASE OVERVIEW AND KEY METRICS
================================================================================

BUSINESS QUESTION:
    What is the overall size and financial performance of the dataset?

PURPOSE:
    Calculate key database-level metrics to establish a general overview
    of customers, products, sales transactions, and revenue.

METRICS:
    - Total customers
    - Total products
    - Total sales records
    - Distinct sales orders
    - Total revenue
    - Total quantity sold
    - Average selling price
    - Average order value (AOV)

================================================================================
*/

SELECT
    'Total Customers' AS Metric,
    COUNT(*) AS Value
FROM gold.dim_customers

UNION ALL

SELECT
    'Total Products',
    COUNT(*)
FROM gold.dim_products

UNION ALL

SELECT
    'Total Sales Records',
    COUNT(*)
FROM gold.fact_sales

UNION ALL

SELECT
    'Distinct Orders',
    COUNT(DISTINCT order_number)
FROM gold.fact_sales

UNION ALL

SELECT
    'Total Revenue',
    SUM(sales_amount)
FROM gold.fact_sales

UNION ALL

SELECT
    'Total Quantity Sold',
    SUM(quantity)
FROM gold.fact_sales

UNION ALL

SELECT
    'Average Selling Price',
    AVG(price)
FROM gold.fact_sales

UNION ALL

SELECT
    'Average Order Value (AOV)',
    ROUND(
        CAST(SUM(sales_amount) AS FLOAT) /
        NULLIF(COUNT(DISTINCT order_number), 0),
        2
    )
FROM gold.fact_sales;


/*
================================================================================
END OF SCRIPT
================================================================================

SUMMARY:
    This script establishes the foundation for the Advanced SQL Business
    Analysis project by exploring the database structure, inspecting sample
    data, identifying dataset coverage, and calculating key metrics.

    The findings provide the necessary context for subsequent analyses:

        01. Database Exploration
        02. Sales Performance Analysis
        03. Customer Analysis
        04. Product Analysis
        05. Advanced Business Insights

================================================================================
*/
