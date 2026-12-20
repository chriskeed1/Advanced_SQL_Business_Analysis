
/*
================================================================================
PROJECT:        Advanced SQL Business Analysis
SCRIPT:         03_customer_analysis.sql
DATABASE:       DataWarehouse
SCHEMA:         gold

================================================================================
SCRIPT DESCRIPTION
================================================================================

This script performs customer-level analysis using customer demographic
information and historical sales transactions.

It examines customer purchasing activity, calculates customer performance
metrics, measures customer lifespan, estimates customer age, and classifies
customers into meaningful business segments.

The analysis applies SQL techniques including:
    - Common Table Expressions (CTEs)
    - Aggregate functions
    - JOIN operations
    - Date and time functions
    - Conditional logic using CASE
    - NULL handling
    - Window and analytical calculations

================================================================================
OVERALL PURPOSE
================================================================================

To understand customer purchasing behaviour, evaluate customer value,
measure customer activity over time, and classify customers based on
their purchasing history.

================================================================================
BUSINESS QUESTIONS ANSWERED
================================================================================

1. CUSTOMER SALES SUMMARY
   - How many orders has each customer placed?
   - How much has each customer spent?
   - How many products has each customer purchased?

2. CUSTOMER PROFILE ANALYSIS
   - What demographic information is available for customers?
   - How do customer profiles relate to their purchasing activity?

3. CUSTOMER LIFESPAN ANALYSIS
   - When did each customer make their first purchase?
   - When did each customer make their most recent purchase?
   - How long has each customer been active in the dataset?

4. CUSTOMER PERFORMANCE KPIs
   - What is each customer's average order value?
   - What is each customer's average monthly spending?
   - How frequently do customers make purchases?

5. CUSTOMER AGE ANALYSIS
   - How old are customers based on their birth dates?
   - What is the age distribution of the customer base?

6. CUSTOMER SEGMENTATION
   - Which customers qualify as VIP customers?
   - Which customers are classified as Regular customers?
   - Which customers are classified as New customers?

================================================================================
METHODOLOGY
================================================================================

1. Aggregate sales transactions at customer level.
2. Join customer demographic information with sales records.
3. Identify first and last purchase dates.
4. Calculate customer lifespan and purchasing KPIs.
5. Estimate customer age using the dataset reference date.
6. Classify customers using spending and lifespan criteria.

================================================================================
IMPORTANT ANALYTICAL NOTES
================================================================================

- The reference date is based on the latest order date in the dataset.
- Customer lifespan is measured using calendar month boundaries.
- Average monthly spending uses lifespan plus one to account for inclusive
  calendar months.
- Customer segmentation uses the defined spending and lifespan thresholds.
- The analysis includes customers with sales transactions.

================================================================================
*/


/*
================================================================================
TASK 1: CUSTOMER SALES SUMMARY
================================================================================

PURPOSE:
    Calculate key sales metrics for individual customers.

BUSINESS OBJECTIVE:
    Understand customer purchasing activity and identify the contribution
    of individual customers to overall sales.

BUSINESS QUESTIONS:
    - How many distinct orders has each customer placed?
    - How many product units has each customer purchased?
    - How many distinct products has each customer purchased?
    - How much total revenue has each customer generated?

METHODOLOGY:
    Join customer and sales records using customer_key and aggregate
    purchasing metrics at customer level.

================================================================================
*/

SELECT
    c.customer_key,
    c.customer_id,
    c.first_name,
    c.last_name,

    -- Count distinct orders placed by each customer
    COUNT(DISTINCT f.order_number) AS TotalOrders,

    -- Calculate total quantity purchased by each customer
    SUM(f.quantity) AS TotalQuantity,

    -- Count distinct products purchased by each customer
    COUNT(DISTINCT f.product_key) AS TotalProducts,

    -- Calculate total spending by each customer
    SUM(f.sales_amount) AS TotalSpending

FROM gold.dim_customers c

INNER JOIN gold.fact_sales f
    ON c.customer_key = f.customer_key

GROUP BY
    c.customer_key,
    c.customer_id,
    c.first_name,
    c.last_name

ORDER BY
    TotalSpending DESC;


/*
================================================================================
TASK 2: CUSTOMER PROFILE ANALYSIS
================================================================================

PURPOSE:
    Combine customer demographic information with purchasing activity.

BUSINESS OBJECTIVE:
    Develop a customer-level view that connects demographic characteristics
    with historical purchasing behaviour.

BUSINESS QUESTIONS:
    - What country is each customer from?
    - What is each customer's gender and marital status?
    - How does each customer's purchasing activity look?
    - What are the demographic characteristics of the customer base?

METHODOLOGY:
    Join the customer dimension with the sales fact table and aggregate
    sales metrics for each customer.

================================================================================
*/

SELECT
    c.customer_key,
    c.customer_id,
    c.first_name,
    c.last_name,
    c.country,
    c.gender,
    c.marital_status,
    c.birthdate,

    -- Calculate distinct orders per customer
    COUNT(DISTINCT f.order_number) AS TotalOrders,

    -- Calculate total quantity purchased
    SUM(f.quantity) AS TotalQuantity,

    -- Calculate distinct products purchased
    COUNT(DISTINCT f.product_key) AS TotalProducts,

    -- Calculate total customer spending
    SUM(f.sales_amount) AS TotalSpending

FROM gold.dim_customers c

INNER JOIN gold.fact_sales f
    ON c.customer_key = f.customer_key

GROUP BY
    c.customer_key,
    c.customer_id,
    c.first_name,
    c.last_name,
    c.country,
    c.gender,
    c.marital_status,
    c.birthdate

ORDER BY
    TotalSpending DESC;


/*
================================================================================
TASK 3: CUSTOMER LIFESPAN ANALYSIS
================================================================================

PURPOSE:
    Determine the purchasing lifespan of each customer using their first
    and most recent recorded purchase dates.

BUSINESS OBJECTIVE:
    Understand how long customers have been active in the sales dataset.

BUSINESS QUESTIONS:
    - When did each customer first purchase?
    - When did each customer last purchase?
    - How many months of purchasing activity does each customer have?

METHODOLOGY:
    1. Identify the earliest and latest order dates for each customer.
    2. Calculate the difference in calendar months between the dates.

================================================================================
*/

SELECT
    c.customer_key,
    c.customer_id,
    c.first_name,
    c.last_name,

    -- Identify the customer's first recorded purchase date
    MIN(f.order_date) AS FirstOrderDate,

    -- Identify the customer's most recent recorded purchase date
    MAX(f.order_date) AS LastOrderDate,

    -- Calculate customer lifespan in calendar months
    DATEDIFF(
        MONTH,
        MIN(f.order_date),
        MAX(f.order_date)
    ) AS CustomerLifeSpan_Months

FROM gold.dim_customers c

INNER JOIN gold.fact_sales f
    ON c.customer_key = f.customer_key

WHERE f.order_date IS NOT NULL

GROUP BY
    c.customer_key,
    c.customer_id,
    c.first_name,
    c.last_name

ORDER BY
    CustomerLifeSpan_Months DESC;


/*
================================================================================
TASK 4: CUSTOMER PERFORMANCE KPIs
================================================================================

PURPOSE:
    Calculate key performance indicators that describe customer purchasing
    value and spending behaviour.

BUSINESS OBJECTIVE:
    Evaluate customer value using spending, order frequency, and average
    purchasing metrics.

BUSINESS QUESTIONS:
    - What is each customer's total spending?
    - What is the average order value for each customer?
    - What is each customer's average monthly spending?
    - How many distinct orders has each customer placed?

METHODOLOGY:
    1. Determine the dataset reference date.
    2. Aggregate customer-level sales metrics.
    3. Calculate customer lifespan.
    4. Calculate average order value and average monthly spending.

================================================================================
*/

-- STEP 1: Determine the latest order date in the dataset

WITH ReferenceDate AS (
    SELECT
        MAX(order_date) AS RefDate
    FROM gold.fact_sales
),

-- STEP 2: Aggregate customer-level purchasing metrics

CustomerMetrics AS (
    SELECT
        c.customer_key,
        c.customer_id,
        c.first_name,
        c.last_name,

        COUNT(DISTINCT f.order_number) AS TotalOrders,
        SUM(f.quantity) AS TotalQuantity,
        COUNT(DISTINCT f.product_key) AS TotalProducts,
        SUM(f.sales_amount) AS TotalSpending,

        MIN(f.order_date) AS FirstOrderDate,
        MAX(f.order_date) AS LastOrderDate

    FROM gold.dim_customers c

    INNER JOIN gold.fact_sales f
        ON c.customer_key = f.customer_key

    WHERE f.order_date IS NOT NULL

    GROUP BY
        c.customer_key,
        c.customer_id,
        c.first_name,
        c.last_name
)

-- STEP 3: Calculate customer performance KPIs

SELECT
    cm.customer_key,
    cm.customer_id,
    cm.first_name,
    cm.last_name,

    cm.TotalOrders,
    cm.TotalQuantity,
    cm.TotalProducts,
    cm.TotalSpending,

    cm.FirstOrderDate,
    cm.LastOrderDate,

    -- Calculate customer lifespan in calendar months
    DATEDIFF(
        MONTH,
        cm.FirstOrderDate,
        cm.LastOrderDate
    ) AS CustomerLifeSpan_Months,

    -- Calculate months since the customer's last purchase
    DATEDIFF(
        MONTH,
        cm.LastOrderDate,
        rd.RefDate
    ) AS MonthsSinceLastOrder,

    -- Calculate average spending per distinct order
    ROUND(
        CAST(cm.TotalSpending AS FLOAT) /
        NULLIF(cm.TotalOrders, 0),
        2
    ) AS AverageOrderValue,

    -- Calculate average monthly spending using inclusive months
    ROUND(
        CAST(cm.TotalSpending AS FLOAT) /
        NULLIF(
            DATEDIFF(
                MONTH,
                cm.FirstOrderDate,
                cm.LastOrderDate
            ) + 1,
            0
        ),
        2
    ) AS AverageMonthlySpending

FROM CustomerMetrics cm

CROSS JOIN ReferenceDate rd

ORDER BY
    cm.TotalSpending DESC;


/*
================================================================================
TASK 5: CUSTOMER AGE ANALYSIS
================================================================================

PURPOSE:
    Calculate customer ages using birth dates and the latest order date
    available in the dataset.

BUSINESS OBJECTIVE:
    Understand the age characteristics of the customer base and support
    demographic analysis.

BUSINESS QUESTIONS:
    - How old is each customer?
    - What is the age distribution of the customer base?
    - How can customer age be incorporated into customer-level analysis?

METHODOLOGY:
    1. Retrieve the latest order date as the reference date.
    2. Calculate the difference in years between birth date and reference date.
    3. Adjust the result if the customer's birthday has not yet occurred
       in the reference year.

================================================================================
*/

-- STEP 1: Determine the dataset reference date

WITH ReferenceDate AS (
    SELECT
        MAX(order_date) AS RefDate
    FROM gold.fact_sales
)

-- STEP 2: Calculate customer age

SELECT
    c.customer_key,
    c.customer_id,
    c.first_name,
    c.last_name,
    c.birthdate,

    rd.RefDate AS ReferenceDate,

    -- Calculate completed years of age
    DATEDIFF(
        YEAR,
        c.birthdate,
        rd.RefDate
    )
    -
    CASE
        WHEN DATEADD(
            YEAR,
            DATEDIFF(YEAR, c.birthdate, rd.RefDate),
            c.birthdate
        ) > rd.RefDate
        THEN 1
        ELSE 0
    END AS CustomerAge

FROM gold.dim_customers c

CROSS JOIN ReferenceDate rd

WHERE
    c.birthdate IS NOT NULL

ORDER BY
    CustomerAge;


/*
================================================================================
TASK 6: CUSTOMER SEGMENTATION
================================================================================

PURPOSE:
    Classify customers into meaningful business segments using their
    purchasing lifespan and total spending.

BUSINESS OBJECTIVE:
    Identify high-value customers, established customers, and newer customers
    to support customer relationship management and targeted marketing.

BUSINESS QUESTIONS:
    - Which customers qualify as VIP customers?
    - Which customers are classified as Regular customers?
    - Which customers are classified as New customers?
    - How does customer spending and purchasing history differ across segments?

SEGMENTATION CRITERIA:

    VIP:
        Customer lifespan is at least 12 months AND total spending exceeds 5000.

    REGULAR:
        Customer lifespan is at least 12 months AND total spending is
        less than or equal to 5000.

    NEW:
        Customer lifespan is less than 12 months.

METHODOLOGY:
    1. Determine the dataset reference date.
    2. Aggregate customer purchasing metrics.
    3. Calculate customer lifespan.
    4. Apply CASE expressions to assign customer segments.

================================================================================
*/

-- STEP 1: Determine the dataset reference date

WITH ReferenceDate AS (
    SELECT
        MAX(order_date) AS RefDate
    FROM gold.fact_sales
),

-- STEP 2: Calculate customer-level purchasing metrics

CustomerAnalysis AS (
    SELECT
        c.customer_key,
        c.customer_id,
        c.first_name,
        c.last_name,
        c.country,
        c.gender,
        c.birthdate,

        COUNT(DISTINCT f.order_number) AS TotalOrders,
        SUM(f.quantity) AS TotalQuantity,
        COUNT(DISTINCT f.product_key) AS TotalProducts,
        SUM(f.sales_amount) AS TotalSpending,

        MIN(f.order_date) AS FirstOrderDate,
        MAX(f.order_date) AS LastOrderDate

    FROM gold.dim_customers c

    INNER JOIN gold.fact_sales f
        ON c.customer_key = f.customer_key

    WHERE f.order_date IS NOT NULL

    GROUP BY
        c.customer_key,
        c.customer_id,
        c.first_name,
        c.last_name,
        c.country,
        c.gender,
        c.birthdate
)

-- STEP 3: Assign customers to business segments

SELECT
    ca.customer_key,
    ca.customer_id,
    ca.first_name,
    ca.last_name,
    ca.country,
    ca.gender,
    ca.birthdate,

    ca.TotalOrders,
    ca.TotalQuantity,
    ca.TotalProducts,
    ca.TotalSpending,

    ca.FirstOrderDate,
    ca.LastOrderDate,

    -- Calculate customer lifespan
    DATEDIFF(
        MONTH,
        ca.FirstOrderDate,
        ca.LastOrderDate
    ) AS CustomerLifeSpan_Months,

    -- Classify customers based on spending and lifespan
    CASE
        WHEN DATEDIFF(
            MONTH,
            ca.FirstOrderDate,
            ca.LastOrderDate
        ) >= 12
        AND ca.TotalSpending > 5000
            THEN 'VIP'

        WHEN DATEDIFF(
            MONTH,
            ca.FirstOrderDate,
            ca.LastOrderDate
        ) >= 12
        AND ca.TotalSpending <= 5000
            THEN 'Regular'

        ELSE 'New'
    END AS CustomerSegment

FROM CustomerAnalysis ca

ORDER BY
    ca.TotalSpending DESC;


/*
================================================================================
END OF SCRIPT
================================================================================

SUMMARY:
    This script provides a comprehensive customer-level analysis by examining
    purchasing activity, customer demographics, lifespan, performance KPIs,
    age, and customer segmentation.

    The six analyses provide insights into:

        1. Customer sales and purchasing activity.
        2. Customer demographic profiles.
        3. Customer purchasing lifespan.
        4. Customer performance indicators.
        5. Customer age characteristics.
        6. Customer value and lifespan-based segmentation.

    These findings can support customer relationship management, customer
    profiling, targeted marketing, and customer value assessment.

IMPORTANT INTERPRETATION NOTES:

    - The analysis focuses on customers with recorded sales transactions.
    - Customer lifespan is calculated using DATEDIFF(MONTH), which counts
      calendar month boundaries rather than complete elapsed months.
    - Average monthly spending uses lifespan plus one to count inclusive
      calendar months.
    - Customer age is calculated using the latest order date in the dataset.
    - VIP and Regular classifications use a spending threshold of 5000.
    - The New segment represents customers with a recorded lifespan of less
      than 12 calendar months, not necessarily customers who purchased recently.
    - The currency of the 5000 spending threshold should be verified before
      assigning a currency label.

================================================================================
*/
