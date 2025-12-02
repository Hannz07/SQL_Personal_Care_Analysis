# Introduction
Personal care and beauty products 🧴💅🏻 are among the fastest-growing categories in the e-commerce industry 📱 🛒 With increasing competition, it becomes essential to understand sales patterns, customer behavior, and product performance. This project aims to analyze beauty product sales data from an e-commerce platform to uncover meaningful insights that can support better business decision-making 📊 📈

# Background
👨🏻‍💻 As a data analyst, this analysis focuses on several key areas, including **product-level sales performance, time-based sales trends, customer behavior, and regional sales distribution.** Through this project, I aim to provide a comprehensive overview of the beauty category’s performance and reveal insights that can be leveraged for future business strategies 🧩

## 🔍 The questions that I wanted to answer through my SQL queries were:

### I. Sales Performance Overview
1. Total Sales per Product
2. Product with Maximum & Minimum Sales

### II. Time-Based Performance
3. Monthly Quantity Sold (2024)
4. Seasonality product sales (2023-2025)

### III. Customer Analytics
5. Top 10 highest-spending customers
6. Customers with >3 purchases/year in beauty product
7. Repeat purchase rate

### IV. Product & Pricing Analysis
8. Average price per category
9. Highest & lowest profit margin products

### V. Regional performance
10. Top country contributing to sales

# Tools I Used
-	**SQL:** The backbone of my analysis, allowing me to query the database and unearth critical insights
-	**MySQL:** The database management system I chose
-	**Tableau:** Create simple visualizations from query result
-	**Git & GitHub:** Essential for version control and sharing my SQL scripts and analysis, ensuring collaboration and project tracking

# Data Preparation
The data used in this project is [Synthetic E-commerce Transactions + Clickstream (2020–2025)](https://www.kaggle.com/datasets/wafaaelhusseini/e-commerce-transactions-clickstream) data from the **Kaggle platform**. A fully synthetic multi-table dataset modeling an online store: customers, products, sessions, clickstream events, orders, order items, and reviews. Built with Faker and heuristic funnels to resemble real-world browsing and purchase behavior.

**Tables**
- `customers.csv` — customer profiles, signup dates, country, opt-in
- `products.csv` — catalog with categories, prices, costs, margins
- `sessions.csv` — session metadata (device, source, start time, country)
- `events.csv` — page_view / add_to_cart / checkout / purchase with timestamps
- `orders.csv` — order headers (payment, discount, totals)
- `order_items.csv` — line items (quantity, unit price, line total)
- `reviews.csv` — product ratings & short text reviews

For this project, I only use tables for customers, products, orders, and order items. Here's the ERD from the dataset:

![ERD](assets/ERD.png)
*Entity Relationship Diagram (ERD) from ecommerce dataset. I used [diagram.io](https://dbdiagram.io/home) for created this ERD*

# The Analysis

## I. Sales Performance Order
### 1. Find the top 10 best-selling beauty products!
The purpose of this analysis is to identify the top 10 beauty products with the highest total sales. To achieve this, I used the `SUM()` function to calculate total sales per product, followed by `ORDER BY` and `LIMIT` to extract the top-performing items.

```sql
SELECT
	p.product_name,
    SUM(oi.line_total_usd) as total_sales
FROM
	products p
JOIN 
	order_items oi ON p.product_id = oi.product_id
WHERE
	p.category = 'Beauty'
GROUP BY
	p.product_name
ORDER BY
	total_sales DESC
LIMIT
	10;
```
![Top 10 Products Based on Total Sales](assets/1_Top_10_Products_Based_on_Total_Sales.png)
*Barh chart visualizing for the top 10 products based on total sales. I used Tableau for created this chart from my SQL query results*

The bar chart shows that **Sunscreen Moccasin 939** ranks as the best-selling product in the beauty category. Interestingly, the entire **top 10 list is dominated by sunscreen products**. This indicates a strong market demand for sunscreen and highlights its position as the most sought-after item within the beauty segment.

### 2. Which beauty products have the highest and lowest sales?
To identify the highest and lowest-selling products, I used CTEs and subqueries to create intermediate result sets, combined with aggregation functions (SUM, MAX, MIN) and window functions (OVER) to rank and evaluate product performance.

```sql
WITH sales_product_beauty AS (
	SELECT
		p.product_name,
        SUM(oi.line_total_usd) AS total_sales
	FROM 
		products p
	JOIN 
		order_items oi ON p.product_id = oi.product_id
	WHERE
		p.category = 'Beauty'
	GROUP BY
		product_name
)

SELECT
	product_name,
    total_sales
FROM (
	SELECT
		*,
        MAX(total_sales) OVER() AS max_sales,
        MIN(total_sales) OVER() AS min_sales
	FROM
		sales_product_beauty
) t
WHERE
	total_sales = max_sales
    OR total_sales = min_sales;
```

**Table of beauty products have the highest and lowest sales**
| Product Name | Total Sales ($) |
| :--- | :--- |
| Sunscreen Moccasin 939 | 7.315,40 |
| Conditioner LightGray 973 | 647,45 |

The results align with earlier findings: **Sunscreen Moccasin 939** is the top-performing product with total sales of **$7.315,4**, while **Conditioner LightGray 973** has the lowest sales at **$647,45**

These insights are valuable for shaping business strategies, particularly in stock management and targeted marketing for both high- and low-performing products.

## II. Time Based Performance
### 3. What is the total number of beauty products sold per month in 2024?
To identify seasonal demand patterns, I used the SUM aggregation function and grouped the data by month within the year 2024. This approach allows us to observe how demand fluctuates on a month-to-month basis.

```sql
SELECT
    MONTH(o.order_time) AS month_number,
    DATE_FORMAT(o.order_time, '%M') AS month_name,
    SUM(oi.quantity) AS total_quantity
FROM
	products p
JOIN
	order_items oi ON p.product_id = oi.product_id
JOIN
	orders o ON oi.order_id = o.order_id
WHERE
	YEAR(o.order_time) = 2024
    AND p.category = 'Beauty'
GROUP BY
    MONTH(o.order_time),
    DATE_FORMAT(o.order_time, '%M')
ORDER BY
	month_number;
```

![Total number of beauty products sold per month in 2024](assets/3_Total_number_of_beauty_products_sold_per_month_in_2024.png)
*Bar chart visualizing for the total number of beauty products sold per month in 2024. I used Tableau for created this chart from my SQL query results*

The results show that the average monthly demand for personal care products in 2024 was **192 units**. **August** recorded the highest demand at **217 units**, while **June** had the lowest demand with **167 units**. These findings highlight a seasonal pattern that can support stock planning and marketing strategy decisions.

### 4. Is there seasonality in beauty product sales during 2023–2025?

```sql
WITH sales_monthly AS (
    SELECT
        DATE_FORMAT(o.order_time, '%Y-%m') As year_months,
        YEAR(o.order_time) AS year,
        SUM(oi.line_total_usd) AS total_sales
    FROM 
		orders o
    JOIN 
		order_items oi ON o.order_id = oi.order_id
    JOIN 
		products p ON p.product_id = oi.product_id
    WHERE 
		p.category = 'Beauty'
        AND YEAR(order_time) BETWEEN 2023 AND 2025
    GROUP BY 
		DATE_FORMAT(o.order_time, '%Y-%m'),
        YEAR(o.order_time)
)
SELECT
    year_months,
    total_sales,
    ROUND(
        total_sales / SUM(total_sales) OVER (PARTITION BY year) * 100,
        2
    ) AS monthly_percentage
FROM 
	sales_monthly
ORDER BY 
	year_months;
```
![Seasonality in beauty product sales during 2023–2025](assets/4_Seasonality_in_beauty_product_sales_during_2023–2025.png)
*Bar chart & line chart visualizing for the seasonality in beauty product sales during 2023–2025. I used Tableau for created those charts from my SQL query results*

Based on the chart, personal care product sales display a **clear and consistent seasonal pattern** from 2023 to 2025. Each year, sales tend to **rise during the second and third quarters**, followed by a **decline in the fourth quarter**. This recurring pattern indicates a stable annual seasonality cycle.

Sales peaks typically occur in the **middle of the year**, likely driven by factors such as weather changes, mid-year holidays, increased outdoor activities, and higher demand for products like sunscreen and body care during warmer months.

In contrast, the beginning and end of the year show lower sales levels, suggesting weaker demand during these periods.

Overall, the data strongly suggests that personal care sales exhibit a clear seasonality trend, with mid-year peaks and end-of-year declines occurring consistently over the observed period.


## III. Customer Analytics
### 5. Who are the top 10 customers with the highest total purchases in the beauty category?
To identify priority customers (high-value customers) who are suitable targets for a loyalty program, I calculated and ranked the total transaction value for each customer. Using this query, we can determine the top 10 customers with the highest purchase value, representing the most significant contributors to beauty category sales.

```sql
SELECT
	c.*,
    sb.total_sales
FROM
	customers c
JOIN (
	SELECT
		o.customer_id,
        SUM(oi.line_total_usd) AS total_sales
	FROM
		products p
	JOIN
		order_items oi ON p.product_id = oi.product_id
	JOIN
		orders o ON oi.order_id = o.order_id
	WHERE
		p.category = 'Beauty'
	GROUP BY
		o.customer_id
) sb ON c.customer_id = sb.customer_id
ORDER BY
	sb.total_sales DESC
LIMIT
	10;
```
**Table of the top 10 customers with the highest total purchases in the beauty category**
| Customer ID | Customer Name | Email | Country | Age | Signup Date | Marketing Opt-in | Total Sales ($) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 14540 | Michelle Love | joycemichael@example.org | GB | 49 | 2024-02-05 | 0 | 852,71 |
| 3586 | Gregory Moore | xrose@example.org | MX | 56 | 2020-02-05 | 1 | 834,61 |
| 9086 | Debbie Faulkner | joshuacox@example.net | BR | 29 | 2024-05-23 | 0 | 829,75 |
| 15940 | Anita Williams | joshuarice@example.org | AU | 55 | 2022-07-17 | 1 | 772,82 |
| 1427 | Justin Stevens | amandagarrett@example.com | SE | 21 | 2024-06-24 | 0 | 708,04 |
| 14227 | Austin Johnson | quinnheather@example.org | US | 63 | 2024-10-20 | 0 | 698,23 |
| 741 | Donna Wood | laura01@example.org | US | 41 | 2022-04-26 | 1 | 685,47 |
| 117 | Ryan Cook | jorgerodriguez@example.com | US | 75 | 2025-01-03 | 1 | 675,47 |
| 13731 | Derrick Padilla | jacob87@example.org | AU | 60 | 2021-09-28 | 1 | 665,83 |
| 1779 | Alicia Lopez | rebecca12@example.net | US | 24 | 2022-06-27 | 0 | 662,53 |

### 6. Find customers who have purchased beauty products more than 3 times in 2025!
In the customer analysis section, I evaluated the level of customer engagement for the current year (2025) by calculating the number of unique transactions made by each customer in the **beauty** product category. This calculation uses `COUNT(DISTINCT order_id)` to ensure that each transaction is counted only once, even if it contains multiple items.

```sql
SELECT
	c.customer_id,
    c.customer_name,
    COUNT(DISTINCT (o.order_id)) AS beauty_order_count
FROM 
	customers c
JOIN 
	orders o ON c.customer_id = o.customer_id
JOIN 
	order_items oi ON o.order_id = oi.order_id
JOIN 
	products p ON oi.product_id = p.product_id
WHERE
	p.category = 'Beauty'
    AND YEAR(o.order_time) = 2025
GROUP BY
	c.customer_id,
    c.customer_name
HAVING
	beauty_order_count >= 3;
```
**Customers who have purchased beauty products more than 3 times in 2025**
| Customer ID | Customer Name | Beauty Order Count |
| :--- | :--- | :--- |
| 8977 | Laura Valencia | 3 |

Based on the query results, only **one customer** made **three or more purchases** in 2025. Meanwhile, **34 customers** recorded **two purchases** during the same period.

### 7. What is the repeat purchase rate for the beauty category?
To calculate the repeat purchase rate (RPR), I applied the following formula:

**Repeat Purchase Rate =
Number of customers who purchased more than once ÷ Total number of customers who purchased the category**

```sql
WITH personal_care_customers AS(
	SELECT
		c.customer_id,
        COUNT(DISTINCT (o.order_id)) AS total_orders
	FROM
		customers c
	JOIN 
		orders o ON c.customer_id = o.customer_id
	JOIN 
		order_items oi ON o.order_id = oi.order_id
	JOIN 
		products p ON oi.product_id = p.product_id
	WHERE
		p.category = 'Beauty'
	GROUP BY
		c.customer_id
)

SELECT
	ROUND((SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
		/ COUNT(*)) * 100, 2) AS repeat_purchase_rate
FROM 
	personal_care_customers;
```
The result shows that the repeat purchase rate is **18,96%**, which is considered low compared to common industry benchmarks, typically ranging from **20–30%**. This indicates that most customers in the beauty category make only a single purchase and do not yet demonstrate strong repeat buying behavior.

## IV. Product & Pricing Analysis
### 8. What is the average price per category of beauty products?
To answer this question, we first needed information about the product sub-categories within the beauty category. Since the products table does not contain a dedicated sub-category field, I created a new classification using conditional logic and the `LIKE` function to group products based on identifiable naming patterns.

```sql
SELECT
    CASE
		WHEN product_name LIKE '%conditioner%' THEN 'conditioner'
        WHEN product_name LIKE '%lipstick%' THEN 'lipstick'
        WHEN product_name LIKE '%moisturizer%' THEN 'moisturizer'
        WHEN product_name LIKE '%serum%' THEN 'serum'
        WHEN product_name LIKE '%shampoo%' THEN 'shampoo'
        WHEN product_name LIKE '%sunscreen%' THEN 'sunscreen'
        ELSE 'other'
	END AS category_product,
    AVG(price_usd) AS avg_per_category_product
FROM
	products
WHERE
	category = 'Beauty'
GROUP BY
	category_product
ORDER BY
	avg_per_category_product DESC;
```

![The average price per category of beauty products](assets/8_the_average_price_per_category_of_beauty_products.png)
*Barh chart visualizing for the average price per category of beauty products. I used Tableau for created this chart from my SQL query results*

The analysis reveals that the sub-categories sunscreen, lipstick, conditioner and serum have the highest average prices compared to other beauty sub-categories. This indicates that these product groups tend to fall within the more premium price segment in the beauty category.

### 9. Which products have the highest and lowest profit margins in the beauty product category?

```sql
WITH margin_product_beauty AS (
	SELECT
		product_name,
        margin_usd,
        MAX(margin_usd) OVER () AS max_margin,
		MIN(margin_usd) OVER () AS min_margin
	FROM
		products
	WHERE
		category = 'Beauty'
)

SELECT
	product_name,
    margin_usd
FROM
	margin_product_beauty
WHERE
	margin_usd = max_margin
    OR margin_usd = min_margin;
```

**Table of products have the highest and lowest profit margins in the beauty product category**
| Product Name | Margin ($) |
| :--- | :--- |
| Serum LightGreen 493 | 54,31 |
| Lipstick RosyBrown 771 | 1,36 |

From these results, we can determine which products have the highest and lowest margins in order to implement strategies focused on increasing volume or profits.

## V. Regional Performance
### 10. Find the top 5 countries that contribute the most to sales!

```sql
SELECT
	o.country,
    SUM(oi.line_total_usd) AS total_sales
FROM
	orders o
JOIN
	order_items oi ON o.order_id = oi.order_id
JOIN
	products p ON oi.product_id = p.product_id
WHERE
	category = 'Beauty'
GROUP BY
	country
ORDER BY
	total_sales DESC
LIMIT
	5;
```
![Top 5 countries that contribute the most to sales](assets/10_Top_5_countries_that_contribute_the_most_to_sales.png)
*Barh chart visualizing for the top 5 countries that contribute the most to sales. I used Tableau for created this chart from my SQL query results*

The United State (US) is the region with the highest sales compared to other countries. Based on this finding, the company can strengthen its presence in this market by optimizing product availability, expanding marketing initiatives, and aligning the product offerings with local consumer preferences.

# What I Learned
Through this project, I was able to apply several SQL skills, including:

- **👨🏻‍💻 Mastering SQL Skills:** Applying various SQL techniques such as CTEs, subqueries, window functions, and data aggregation
- **📊 Visualization Data:** Building clear and effective data visualizations to support analytical storytelling
- **💡 Analytics & Business Thinking :** Enhanced my knowledge in retail analytics, including sales performance analysis, time-series trends, customer behavior insights, product and pricing evaluation, and translating analytical findings into effective business strategies.

# Conclusions

## Insight
- Sunscreen products consistently rank as the **top-selling category**, indicating strong market demand
- Sales data exhibits **seasonal patterns**, though not sharply pronounced
- The **repeat purchase rate of 18,96%** remains below the typical benchmark (20–30%)
- The *USA* contributes the highest sales volume compared to other regions
- High-value customers identified through total transaction volume can be targeted for **loyalty programs**
- Overall, the beauty category shows strong demand with significant potential to improve customer retention and targeted marketing strategies

## Closing Though

This project provides a comprehensive view of market behavior within the personal care category. The insights gained can serve as a basis for strategic decision-making related to inventory optimization, marketing initiatives, and loyalty program development. In the future, this analysis can be expanded by integrating additional datasets—such as promotional activity, sales channels, or demographic information—to generate even deeper insights.