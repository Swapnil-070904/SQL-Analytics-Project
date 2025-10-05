/* Analyze the yearly performance of products by comparing their sales 
to both the average sales performance of the product and the previous year's sales */

WITH yearly_sales AS (
    SELECT YEAR(s.order_date) AS order_year, p.product_name, SUM(s.sales_amount) AS curr_sales,
           ROUND(AVG(SUM(s.sales_amount)) OVER (PARTITION BY p.product_name), 2) AS average_sales
    FROM fact_sales s
    LEFT JOIN products p ON p.product_key = s.product_key
    WHERE order_date IS NOT NULL
    GROUP BY YEAR(s.order_date), p.product_name
)
SELECT order_year, product_name, curr_sales, average_sales,
    curr_sales - average_sales AS diff_avg,
        CASE 
            WHEN curr_sales - average_sales > 0 THEN 'Above Avg'
            WHEN curr_sales - average_sales < 0 THEN 'Below Avg'
            ELSE 'Avg'
        END AS avg_change,
    curr_sales - LAG(curr_sales) OVER(PARTITION BY product_name ORDER BY order_year) AS py_sale,
        CASE 
            WHEN curr_sales - LAG(curr_sales) OVER(PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increase'  
            WHEN curr_sales - LAG(curr_sales) OVER(PARTITION BY product_name ORDER BY order_year) < 0 THEN 'Decrease'  
            ELSE 'No Change'
        END 'Change'
FROM yearly_sales;