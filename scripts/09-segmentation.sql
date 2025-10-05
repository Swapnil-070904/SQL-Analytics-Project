/*
===============================================================================
Data Segmentation Analysis
===============================================================================
Purpose:
    - To group data into meaningful categories for targeted insights.
    - For customer segmentation, product categorization, or regional analysis.
*/
-- Product Segmentation
WITH sales_range AS(
SELECT product_key, product_name,cost,
    CASE 
        WHEN cost < 100 THEN 'Below 100'
        WHEN cost BETWEEN 100 AND 500 THEN '100-500'
        WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
        ELSE 'Above 1000'
    END AS cost_range
FROM products)
SELECT cost_range, COUNT(product_key) AS product_count
FROM sales_range
GROUP BY cost_range
ORDER BY product_count DESC;


-- Customer Segmentation
WITH customer_sales AS (
    SELECT c.customer_key,MIN(order_date) AS first_purchase,MAX(order_date) AS last_purchase,SUM(sales_amount) AS total_spend,
    TIMESTAMPDIFF(MONTH,MIN(order_date), MAX(order_date)) AS lifespan
    FROM customers c
    RIGHT JOIN fact_sales s ON s.customer_key = c.customer_key
    GROUP BY c.customer_key
)
SELECT customer_segment, COUNT(customer_key) AS customer_count
FROM(
    SELECT customer_key,total_spend,lifespan,
        CASE 
            WHEN lifespan >= 12 AND total_spend > 5000 THEN 'VIP'
            WHEN lifespan >= 12 AND total_spend <= 5000 THEN 'Regular'
            ELSE 'New'
        END AS customer_segment
    FROM customer_sales
)t
GROUP BY customer_segment;