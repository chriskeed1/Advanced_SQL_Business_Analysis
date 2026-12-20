
/*
================================================================================
PROJECT:        Advanced SQL Business Analysis
SCRIPT:         02_sales_performance.sql
DATABASE:       DataWarehouse
SCHEMA:         gold

================================================================================
SCRIPT DESCRIPTION
================================================================================

This script analyses sales performance across different time periods and
product categories using data from the DataWarehouse database.

It examines annual and monthly revenue performance, evaluates revenue growth
over time, and compares the contribution of individual product categories
to overall revenue.

The analysis uses aggregate functions, Common Table Expressions (CTEs),
window functions, date functions, conditional logic, and JOIN operations.

================================================================================
OVERALL PURPOSE
================================================================================

To evaluate sales performance, identify revenue trends, measure growth over
time, and understand the contribution of different product categories to
overall business revenue.

================================================================================
BUSINESS QUESTIONS ANSWERED
================================================================================

1. ANNUAL SALES PERFORMANCE
   - How much revenue does the business generate each year?
   - How many orders are placed annually?
   - How many products are sold each year?

2. YEAR-OVER-YEAR (YoY) ANALYSIS
   - How does annual revenue compare with the previous year?
   - What is the annual revenue growth or decline percentage?
   - Which years experienced growth or decline?

3. MONTHLY SALES PERFORMANCE
   - How much revenue is generated each month?
   - How many orders and product units are sold monthly?
   - How does sales performance vary throughout the year?

4. MONTH-OVER-MONTH (MoM) ANALYSIS
   - How does monthly revenue compare with the previous month?
   - What is the monthly revenue growth or decline percentage?
   - Which months experienced growth or decline?

5. SALES PERFORMANCE BY PRODUCT CATEGORY
   - How much revenue does each product category generate?
   - How many products and orders are associated with each category?
   - What proportion of total revenue does each category contribute?

================================================================================
METHODOLOGY
================================================================================

1. Aggregate sales transactions by year and month.
2. Calculate revenue, order volume, and quantity sold.
3. Apply LAG() to compare current revenue with previous periods.
4. Calculate revenue changes and percentage growth.
5. Use CASE expressions to classify revenue performance.
6. Join sales transactions with product information.
7. Calculate category-level revenue and contribution to total revenue.

================================================================================
*/


/*
================================================================================
TASK 1: ANNUAL SALES PERFORMANCE
================================================================================

PURPOSE:
    Evaluate overall sales performance across different calendar years.

BUSINESS OBJECTIVE:
    Understand annual revenue generation, order volume, and quantity sold.

BUSINESS QUESTIONS:
    - What is the total revenue generated each year?
    - How many distinct orders were recorded annually?
    - How many product units were sold each year?

METHODOLOGY:
    Group sales transactions by order year and calculate key sales metrics.

================================================================================
*/

SELECT
    YEAR(order_date) AS OrderYear,

    -- Calculate total annual revenue
    SUM(sales_amount) AS TotalRevenue,

    -- Count distinct orders placed during the year
    COUNT(DISTINCT order_number) AS TotalOrders,

    -- Calculate total quantity sold during the year
    SUM(quantity) AS TotalQuantitySold

FROM gold.fact_sales

WHERE order_date IS NOT NULL

GROUP BY
    YEAR(order_date)

ORDER BY
    OrderYear;


/*
================================================================================
TASK 2: YEAR-OVER-YEAR (YoY) ANALYSIS
================================================================================

PURPOSE:
    Compare annual revenue performance with the previous year's performance.

BUSINESS OBJECTIVE:
    Measure annual revenue growth or decline and identify changes in
    business performance over time.

BUSINESS QUESTIONS:
    - How has annual revenue changed compared with the previous year?
    - What is the percentage change in annual revenue?
    - Which years experienced revenue growth, decline, or constant performance?

METHODOLOGY:
    1. Calculate annual revenue.
    2. Use LAG() to retrieve the previous year's revenue.
    3. Calculate the difference in annual revenue.
    4. Calculate the year-over-year growth percentage.
    5. Classify annual revenue performance using CASE.

================================================================================
*/

-- STEP 1: Calculate annual revenue

WITH AnnualSales AS (
    SELECT
        YEAR(order_date) AS OrderYear,

        SUM(sales_amount) AS CurrentTotalRevenue

    FROM gold.fact_sales

    WHERE order_date IS NOT NULL

    GROUP BY
        YEAR(order_date)
),

-- STEP 2: Retrieve previous year's revenue

LagSales AS (
    SELECT
        OrderYear,
        CurrentTotalRevenue,

        LAG(CurrentTotalRevenue) OVER (
            ORDER BY OrderYear
        ) AS PreviousTotalRevenue

    FROM AnnualSales
)

-- STEP 3: Calculate revenue changes and classify annual performance

SELECT
    OrderYear,
    CurrentTotalRevenue,
    PreviousTotalRevenue,

    -- Calculate the difference between current and previous year revenue
    CurrentTotalRevenue -
    PreviousTotalRevenue AS RevenueChange,

    -- Calculate year-over-year revenue growth percentage
    CONCAT(
        ROUND(
            CAST(
                (CurrentTotalRevenue - PreviousTotalRevenue)
                AS FLOAT
            ) * 100 /
            NULLIF(PreviousTotalRevenue, 0),
            2
        ),
        '%'
    ) AS RevenueGrowthPercentage,

    -- Classify annual revenue performance
    CASE
        WHEN PreviousTotalRevenue IS NULL
            THEN 'No Previous Year'

        WHEN PreviousTotalRevenue = 0
            THEN 'Undefined'

        WHEN CurrentTotalRevenue > PreviousTotalRevenue
            THEN 'Growth'

        WHEN CurrentTotalRevenue = PreviousTotalRevenue
            THEN 'Constant'

        ELSE 'Decline'
    END AS RevenueTrend

FROM LagSales

ORDER BY
    OrderYear;


/*
================================================================================
TASK 3: MONTHLY SALES PERFORMANCE
================================================================================

PURPOSE:
    Examine sales performance across individual calendar months.

BUSINESS OBJECTIVE:
    Understand monthly revenue generation, order activity, and quantity sold.

BUSINESS QUESTIONS:
    - How much revenue is generated each month?
    - How many orders are placed each month?
    - What is the total quantity sold each month?
    - How does monthly sales performance vary over time?

METHODOLOGY:
    Group sales transactions by both calendar year and month to ensure that
    the same month from different years is treated as a separate period.

================================================================================
*/

SELECT
    YEAR(order_date) AS OrderYear,
    MONTH(order_date) AS OrderMonth,

    -- Count distinct orders within each month
    COUNT(DISTINCT order_number) AS TotalOrders,

    -- Calculate monthly revenue
    SUM(sales_amount) AS TotalRevenue,

    -- Calculate monthly quantity sold
    SUM(quantity) AS TotalQuantitySold

FROM gold.fact_sales

WHERE order_date IS NOT NULL

GROUP BY
    YEAR(order_date),
    MONTH(order_date)

ORDER BY
    OrderYear,
    OrderMonth;


/*
================================================================================
TASK 4: MONTH-OVER-MONTH (MoM) ANALYSIS
================================================================================

PURPOSE:
    Compare monthly revenue with the revenue recorded in the previous month.

BUSINESS OBJECTIVE:
    Monitor short-term revenue movements and identify monthly growth or decline.

BUSINESS QUESTIONS:
    - How has monthly revenue changed compared with the previous month?
    - What is the percentage change in monthly revenue?
    - Which months experienced revenue growth, decline, or constant performance?

METHODOLOGY:
    1. Aggregate sales revenue by year and month.
    2. Use LAG() to retrieve the previous recorded month's revenue.
    3. Calculate the difference in monthly revenue.
    4. Calculate the month-over-month growth percentage.
    5. Classify monthly revenue performance using CASE.

================================================================================
*/

-- STEP 1: Calculate monthly revenue

WITH CurrentRevenue AS (
    SELECT
        YEAR(order_date) AS OrderYear,
        MONTH(order_date) AS OrderMonth,

        SUM(sales_amount) AS CurrentTotalRevenue

    FROM gold.fact_sales

    WHERE order_date IS NOT NULL

    GROUP BY
        YEAR(order_date),
        MONTH(order_date)
),

-- STEP 2: Retrieve previous month's revenue

LagSales AS (
    SELECT
        OrderYear,
        OrderMonth,
        CurrentTotalRevenue,

        LAG(CurrentTotalRevenue) OVER (
            ORDER BY OrderYear, OrderMonth
        ) AS PreviousTotalRevenue

    FROM CurrentRevenue
)

-- STEP 3: Calculate monthly revenue changes and classify performance

SELECT
    OrderYear,
    OrderMonth,
    CurrentTotalRevenue,
    PreviousTotalRevenue,

    -- Calculate the difference between current and previous month revenue
    CurrentTotalRevenue -
    PreviousTotalRevenue AS RevenueChange,

    -- Calculate month-over-month revenue growth percentage
    CONCAT(
        ROUND(
            CAST(
                (CurrentTotalRevenue - PreviousTotalRevenue)
                AS FLOAT
            ) * 100 /
            NULLIF(PreviousTotalRevenue, 0),
            2
        ),
        '%'
    ) AS RevenueGrowthPercentage,

    -- Classify monthly revenue performance
    CASE
        WHEN PreviousTotalRevenue IS NULL
            THEN 'No Previous Month'

        WHEN PreviousTotalRevenue = 0
            THEN 'Undefined'

        WHEN CurrentTotalRevenue > PreviousTotalRevenue
            THEN 'Growth'

        WHEN CurrentTotalRevenue = PreviousTotalRevenue
            THEN 'Constant'

        ELSE 'Decline'
    END AS RevenueTrend

FROM LagSales

ORDER BY
    OrderYear,
    OrderMonth;


/*
================================================================================
TASK 5: SALES PERFORMANCE BY PRODUCT CATEGORY
================================================================================

PURPOSE:
    Evaluate sales performance across different product categories.

BUSINESS OBJECTIVE:
    Identify the contribution of individual product categories to overall
    business revenue and understand their sales performance.

BUSINESS QUESTIONS:
    - How much revenue does each product category generate?
    - How many distinct products are represented in each category's sales?
    - How many orders contain products from each category?
    - What is the total quantity sold by category?
    - What is the average selling price across sales records in each category?
    - What percentage of total revenue does each category contribute?

METHODOLOGY:
    1. Join the sales fact table with the product dimension.
    2. Aggregate sales metrics by product category.
    3. Calculate overall revenue across categories.
    4. Calculate each category's percentage contribution to total revenue.

================================================================================
*/

-- STEP 1: Aggregate sales performance by product category

WITH CategorySales AS (
    SELECT
        p.category,

        -- Count distinct products represented in category sales
        COUNT(DISTINCT p.product_key) AS TotalProducts,

        -- Count distinct orders containing category products
        COUNT(DISTINCT f.order_number) AS TotalOrders,

        -- Calculate total quantity sold by category
        SUM(f.quantity) AS TotalQuantitySold,

        -- Calculate average selling price across sales records
        AVG(f.price) AS AverageSellingPrice,

        -- Calculate total revenue generated by the category
        SUM(f.sales_amount) AS TotalRevenue

    FROM gold.fact_sales f

    LEFT JOIN gold.dim_products p
        ON p.product_key = f.product_key

    GROUP BY
        p.category
)

-- STEP 2: Calculate category contribution to overall revenue

SELECT
    category,
    TotalProducts,
    TotalOrders,
    TotalQuantitySold,
    AverageSellingPrice,
    TotalRevenue,

    -- Calculate total revenue across all categories
    SUM(TotalRevenue) OVER () AS OverallRevenue,

    -- Calculate percentage contribution of each category
    ROUND(
        CAST(TotalRevenue AS FLOAT) * 100 /
        NULLIF(SUM(TotalRevenue) OVER (), 0),
        2
    ) AS RevenueContributionPercentage

FROM CategorySales

ORDER BY
    TotalRevenue DESC;


/*
================================================================================
END OF SCRIPT
================================================================================

SUMMARY:
    This script evaluates sales performance from multiple business perspectives.

    The five analyses provide insights into:

        1. Annual revenue, order volume, and quantity sold.
        2. Year-over-year revenue growth and decline.
        3. Monthly revenue, order volume, and quantity sold.
        4. Month-over-month revenue movements.
        5. Product category performance and revenue contribution.

    These findings help establish an understanding of historical sales
    performance and identify changes in revenue generation over time.

IMPORTANT INTERPRETATION NOTES:

    - YoY analysis compares each year with the previous available year.
    - MoM analysis compares each month with the previous available month.
    - The first available period has no previous period for comparison.
    - AverageSellingPrice in Task 5 is calculated across fact sales records,
      not across distinct products.
    - Category revenue contribution is calculated against the total revenue
      represented in the category-level result.

================================================================================
*/
