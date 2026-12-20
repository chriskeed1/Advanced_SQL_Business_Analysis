
/*
================================================================================
PROJECT:        Advanced SQL Business Analysis
SCRIPT:         05_advanced_business_insights.sql
DATABASE:       DataWarehouse
SCHEMA:         gold

================================================================================
SCRIPT DESCRIPTION
================================================================================

This script performs advanced business analysis using sales data from the
DataWarehouse database.

It explores customer purchasing behaviour, identifies products frequently
purchased together, and analyses monthly product revenue trends.

The script demonstrates the application of:
    - Common Table Expressions (CTEs)
    - Window functions (LAG and ROW_NUMBER)
    - Self-JOIN operations
    - Aggregate functions
    - Date functions
    - Data grouping and filtering
    - Conditional logic using CASE
    - Ranking functions

================================================================================
OVERALL PURPOSE
================================================================================

To extract deeper business insights from sales transactions by analysing
customer purchasing patterns, product associations, and product sales trends.

================================================================================
BUSINESS QUESTIONS ANSWERED
================================================================================

1. CUSTOMER PURCHASING PATTERNS
   - How frequently do customers place orders?
   - What is the sequence of each customer's purchases?
   - How many days pass between consecutive customer orders?

2. PRODUCT AFFINITY ANALYSIS
   - Which products are frequently purchased together?
   - How often do particular product combinations appear in the same order?
   - Which product combinations have the highest purchase frequency?

3. PRODUCT SALES TRENDS ANALYSIS
   - How much revenue does each product generate monthly?
   - How does product revenue compare with its previous recorded sales month?
   - Which products experience revenue growth, decline, or constant performance?

================================================================================
*/


/*
================================================================================
TASK 1: CUSTOMER PURCHASING PATTERNS
================================================================================

PURPOSE:
    Analyse individual customer purchasing behaviour by examining order
    sequences and the time intervals between consecutive purchases.

BUSINESS OBJECTIVE:
    Understand customer purchasing frequency and identify repeat purchasing
    behaviour.

METHODOLOGY:
    1. Remove duplicate customer-order-date records.
    2. Arrange each customer's orders chronologically.
    3. Assign a sequence number to each order.
    4. Use LAG() to retrieve the previous order date.
    5. Calculate the number of days between consecutive orders.

================================================================================
*/

WITH DistinctOrders AS (
    SELECT DISTINCT
        customer_key,
        order_number,
        order_date
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
),

CustomerPurchases AS (
    SELECT
        customer_key,
        order_number,
        order_date,

        -- Assign a chronological sequence to each customer's orders
        ROW_NUMBER() OVER (
            PARTITION BY customer_key
            ORDER BY order_date, order_number
        ) AS OrderSequence,

        -- Retrieve the date of the previous order
        LAG(order_date) OVER (
            PARTITION BY customer_key
            ORDER BY order_date, order_number
        ) AS PreviousOrderDate

    FROM DistinctOrders
)

SELECT
    customer_key,
    order_number,
    order_date,
    OrderSequence,
    PreviousOrderDate,

    -- Calculate the number of days between consecutive orders
    DATEDIFF(
        DAY,
        PreviousOrderDate,
        order_date
    ) AS DaysBetweenOrders

FROM CustomerPurchases

ORDER BY
    customer_key,
    OrderSequence;


/*
================================================================================
TASK 2: PRODUCT AFFINITY ANALYSIS
================================================================================

PURPOSE:
    Identify products frequently purchased together within the same order.

BUSINESS OBJECTIVE:
    Discover common product combinations that can support product bundling,
    cross-selling strategies, and product recommendations.

METHODOLOGY:
    1. Self-join the sales fact table using order numbers.
    2. Match different products appearing in the same order.
    3. Use product key comparison to eliminate duplicate and reversed pairs.
    4. Join the product dimension twice to retrieve actual product names.
    5. Count the distinct orders containing each product combination.
    6. Rank product combinations by purchase frequency.

================================================================================
*/

SELECT
    -- Retrieve actual product names
    p1.product_name AS ProductA,
    p2.product_name AS ProductB,

    -- Count orders containing both products
    COUNT(DISTINCT f1.order_number) AS TimesPurchasedTogether,

    -- Rank product combinations by purchase frequency
    DENSE_RANK() OVER (
        ORDER BY COUNT(DISTINCT f1.order_number) DESC
    ) AS CombinationRank

FROM gold.fact_sales f1

-- Match sales records belonging to the same order
INNER JOIN gold.fact_sales f2
    ON f1.order_number = f2.order_number

    -- Eliminate self-pairs and reversed duplicate combinations
    AND f1.product_key < f2.product_key

-- Retrieve the name of the first product
INNER JOIN gold.dim_products p1
    ON f1.product_key = p1.product_key

-- Retrieve the name of the second product
INNER JOIN gold.dim_products p2
    ON f2.product_key = p2.product_key

GROUP BY
    f1.product_key,
    f2.product_key,
    p1.product_name,
    p2.product_name

ORDER BY
    TimesPurchasedTogether DESC;


/*
================================================================================
TASK 3: PRODUCT SALES TRENDS ANALYSIS
================================================================================

PURPOSE:
    Analyse monthly revenue trends for individual products and compare
    revenue performance across consecutive recorded sales months.

BUSINESS OBJECTIVE:
    Identify products experiencing revenue growth, decline, or constant
    performance over time.

METHODOLOGY:
    1. Calculate monthly revenue for each product.
    2. Use LAG() to retrieve the previous recorded month's revenue.
    3. Calculate the change in monthly revenue.
    4. Calculate the percentage change in revenue.
    5. Classify product revenue performance using CASE.

IMPORTANT NOTE:
    LAG() compares a product's current recorded sales month with its previous
    available recorded sales month. If a product has no sales in an intervening
    calendar month, that missing month is not automatically included as zero.

================================================================================
*/

-- STEP 1: Calculate monthly revenue for each product

WITH MonthlyRevenue AS (
    SELECT
        product_key AS ProductKey,
        YEAR(order_date) AS OrderYear,
        MONTH(order_date) AS OrderMonth,

        SUM(sales_amount) AS RevenuePerMonth

    FROM gold.fact_sales

    WHERE order_date IS NOT NULL

    GROUP BY
        product_key,
        YEAR(order_date),
        MONTH(order_date)
),

-- STEP 2: Retrieve the previous recorded month's revenue

PreviousRevenue AS (
    SELECT
        ProductKey,
        OrderYear,
        OrderMonth,
        RevenuePerMonth,

        LAG(RevenuePerMonth) OVER (
            PARTITION BY ProductKey
            ORDER BY OrderYear, OrderMonth
        ) AS RevenueFromPreviousMonth

    FROM MonthlyRevenue
)

-- STEP 3: Calculate revenue changes and classify performance

SELECT
    pr.ProductKey,
    p.product_name,

    pr.OrderYear,
    pr.OrderMonth,

    pr.RevenuePerMonth,
    pr.RevenueFromPreviousMonth,

    -- Calculate the difference in revenue
    pr.RevenuePerMonth -
    pr.RevenueFromPreviousMonth AS MoMRevenueChange,

    -- Calculate percentage change in revenue
    ROUND(
        CAST(
            pr.RevenuePerMonth - pr.RevenueFromPreviousMonth
            AS FLOAT
        ) * 100 /
        NULLIF(pr.RevenueFromPreviousMonth, 0),
        2
    ) AS MoMGrowthPercentage,

    -- Classify monthly revenue performance
    CASE
        WHEN pr.RevenueFromPreviousMonth IS NULL
            THEN 'No Previous Month'

        WHEN pr.RevenueFromPreviousMonth = 0
            THEN 'Undefined'

        WHEN pr.RevenuePerMonth = pr.RevenueFromPreviousMonth
            THEN 'Constant'

        WHEN pr.RevenuePerMonth > pr.RevenueFromPreviousMonth
            THEN 'Growth'

        ELSE 'Decline'
    END AS GrowthStatus

FROM PreviousRevenue pr

-- Retrieve product names from the product dimension
LEFT JOIN gold.dim_products p
    ON p.product_key = pr.ProductKey

ORDER BY
    pr.ProductKey,
    pr.OrderYear,
    pr.OrderMonth;


/*
================================================================================
END OF SCRIPT
================================================================================

SUMMARY:
    This script demonstrates advanced SQL techniques applied to practical
    business analysis.

    The three analyses provide insights into:
        1. Customer purchasing behaviour.
        2. Products frequently purchased together.
        3. Product revenue trends over time.

================================================================================
*/
