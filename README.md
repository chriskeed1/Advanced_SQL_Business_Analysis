# Advanced_SQL_Business_Analysis
Advanced SQL analysis of sales performance, customer behavior and product insights.
# 📊 Advanced SQL Business Analysis

### Transforming Business Data into Meaningful Insights

## 📌 Project Overview

This project applies advanced SQL techniques to analyse business data and uncover meaningful insights related to sales performance, customer behaviour, product performance and purchasing patterns.

The project builds on **Project 1 – ETL Data Pipeline**, where the raw data was extracted, transformed, cleaned and loaded into a structured Data Warehouse.

Using the prepared Data Warehouse as its foundation, this project focuses on the analytical stage of the data process: transforming structured business data into insights that can support informed decision-making.

The analysis was performed using **Microsoft SQL Server Management Studio (SSMS)**.

## 🔗 Relationship with Project 1: ETL Data Pipeline

This project is a continuation of my ETL Data Pipeline project.

In Project 1, I developed an ETL process to prepare the business data and load it into a structured Data Warehouse.

In this project, I reused that Data Warehouse to perform advanced business analysis.

The workflow demonstrates how data preparation and business intelligence analysis connect within a broader data analytics process.

**Project 1:** Data extraction, transformation, cleaning and loading.

**Project 2:** SQL-based business analysis, insight generation and interpretation.

## 🎯 Project Objectives

The main objectives were to:

- Evaluate overall sales performance and revenue trends.
- Analyse customer purchasing behaviour and customer segments.
- Identify top-performing products and product categories.
- Examine product purchasing relationships.
- Analyse monthly product revenue trends.
- Translate SQL query results into meaningful business insights.

## 🗂️ Database Structure

The project uses a star-schema Data Warehouse consisting of three main tables:

| Table | Description |
|---|---|
| Customer Dimension | Contains customer demographic and profile information. |
| Product Dimension | Contains product names, categories and other product attributes. |
| Sales Fact | Contains transactional sales information, including orders, dates, quantities and revenue. |

The sales fact table connects to the customer and product dimension tables through their respective keys.

## 📁 Project Structure

```text
advanced-sql-business-analysis/
│
├── SQL/
│   ├── 01_database_exploration.sql
│   ├── 02_sales_performance.sql
│   ├── 03_customer_analysis.sql
│   ├── 04_product_analysis.sql
│   └── 05_advanced_business_insights.sql
│
├── Results/
│   ├── 01_Database_Exploration_Results.docx
│   ├── 02_Sales_Performance_Results.docx
│   ├── 03_Customer_Analysis_Results.csv
│   ├── 04_Product_Analysis_Results.csv
│   └── 05_Advanced_Business_Insights_Results.docx
│
└── README.md
```

## 🔍 Analysis and Business Questions

### 01. Database Exploration

**Purpose:** Understand the structure, contents and overall characteristics of the Data Warehouse.

**Business questions:**
- How many customers and products are recorded?
- How many sales transactions are available?
- What period does the sales data cover?
- What are the overall sales and revenue figures?

**SQL techniques:** Database exploration, aggregate functions, COUNT(), SUM(), AVG(), MIN() and MAX().

### 02. Sales Performance Analysis

**Purpose:** Evaluate revenue performance and identify sales trends over time.

**Business questions:**
- How does annual revenue change over time?
- What is the year-over-year revenue growth?
- Which months record stronger sales performance?
- How does revenue change from one month to another?
- Which product categories contribute most to total revenue?

**SQL techniques:** GROUP BY, aggregate functions, Common Table Expressions (CTEs), LAG(), window functions and percentage calculations.

### 03. Customer Analysis

**Purpose:** Examine customer purchasing behaviour, profiles and performance.

**Business questions:**
- How much revenue does each customer generate?
- How do customer profiles relate to purchasing performance?
- What is the purchasing lifespan of each customer?
- Which customers generate the highest spending?
- How does customer age vary across the customer base?
- How can customers be segmented according to purchasing behaviour?

**SQL techniques:** JOINs, GROUP BY, CTEs, CASE statements, DATEDIFF(), aggregate functions and customer segmentation.

### 04. Product Analysis

**Purpose:** Evaluate product-level performance and identify the products contributing most to revenue.

**Business questions:**
- Which products generate the highest revenue?
- Which products attract the most orders and customers?
- How much revenue does each product contribute?
- How do products rank according to revenue?
- Which products perform strongly within their respective categories?

**SQL techniques:** JOINs, CTEs, aggregate functions, DENSE_RANK(), window functions and revenue contribution calculations.

### 05. Advanced Business Insights

**Purpose:** Apply advanced SQL techniques to uncover deeper customer and product relationships.

**Business questions:**
- How frequently do customers make purchases?
- How many days pass between consecutive customer orders?
- Which products are frequently purchased together?
- How does monthly revenue change for individual products?
- Which products experience revenue growth or decline?

**SQL techniques:** Self-JOINs, ROW_NUMBER(), LAG(), CTEs, DATEDIFF(), window functions and advanced aggregations.

## 📈 Key Business Findings

The analyses produced several important findings:

| Area | Key Finding |
|---|---|
| Overall Revenue | Total recorded revenue was 29,356,250. |
| Annual Performance | 2013 was the strongest complete calendar year, generating 16,344,878 in revenue. |
| Product Categories | Bikes contributed 96.46% of total revenue. |
| Customer Behaviour | Approximately 37.1% of analysed customers placed more than one recorded order. |
| Product Affinity | Mountain Bottle Cage and Water Bottle - 30 oz. were the most frequently purchased product combination, appearing together in 1,692 orders. |
| Product Trends | Monthly product revenue analysis identified both growth and decline across products. |

*Note: Revenue figures are presented in the dataset's numerical units because no currency was specified.*

## 🛠️ Tools and Technologies

- **Microsoft SQL Server:** Database management and SQL execution.
- **SQL Server Management Studio (SSMS):** Query development, testing and analysis.
- **GitHub:** Version control and project documentation.
- **Microsoft Word:** Documentation of analytical results and business interpretations.

## 💡 Skills Demonstrated

Through this project, I demonstrate practical experience in:

- Advanced SQL query development.
- Data exploration and analytical thinking.
- Relational database querying and JOIN operations.
- Common Table Expressions (CTEs).
- Window functions and ranking.
- Customer and product segmentation.
- Time-series and trend analysis.
- Business performance measurement.
- Translating analytical results into business insights.

## 🏁 Conclusion

This project demonstrates how SQL can be used beyond basic data retrieval to investigate business performance, understand customer behaviour and identify opportunities for better decision-making.

By building on the Data Warehouse developed in my ETL Data Pipeline project, I demonstrate the ability to work across different stages of the data analytics process, from data preparation to advanced business analysis.

The project forms part of my growing portfolio in **Data Analytics, Business Intelligence and Economics**.

---

**Author:** Chrispin Kamwendo  
**Academic Background:** BA Development Economics  
**Location:** Malawi

⭐ *Thank you for exploring my project!*
