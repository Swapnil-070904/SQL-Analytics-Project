-- Part to whole analysis
SELECT category, product_sales,
       SUM(product_sales) OVER () AS total_sales, sales_percentage
FROM (
    SELECT category, SUM(s.sales_amount) AS product_sales,
        ROUND((SUM(s.sales_amount) / (SELECT SUM(sales_amount) FROM fact_sales)) * 100, 2) AS sales_percentage
    FROM fact_sales s
    LEFT JOIN products p ON p.product_key = s.product_key
    GROUP BY category
) AS sales_data
ORDER BY sales_percentage DESC;