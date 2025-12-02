-- SALES OVERVIEW
-- 1. Find the top 10 best-selling beauty products!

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
    
-- 2. Which beauty products have the highest and lowest sales?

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
    
-- TIME SERIES ANALYSIS
-- 3. What is the total number of beauty products sold per month in 2024?

SELECT
    MONTH(o.order_time) AS month_number,
    DATE_FORMAT(o.order_time, '%M') AS month_name,
    SUM(oi.line_total_usd) AS total_sales
FROM
	products p
JOIN
	order_items oi ON p.product_id = oi.product_id
JOIN
	orders o ON oi.order_id = o.order_id
WHERE
	YEAR(o.order_time) = 2023
    AND p.category = 'Beauty'
GROUP BY
    MONTH(o.order_time),
    DATE_FORMAT(o.order_time, '%M')
ORDER BY
	month_number;

-- 4. Is there seasonality in beauty product sales during 2023–2025?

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

-- CUSTOMER ANALYSIS
-- 5. Who are the top 10 customers with the highest total purchases in the beauty category?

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

-- 6. Find customers who have purchased beauty products more than 3 times in 2025!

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

-- 7. What is the repeat purchase rate for the beauty category?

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

-- 8. What is the average price per category of beauty products?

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

-- 9. Which products have the highest and lowest profit margins in the beauty product category?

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

-- REGIONAL PERFORMANCE
-- 10. Find the top 5 countries that contribute the most to sales.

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


