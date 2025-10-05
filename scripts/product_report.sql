/*
===============================================================================
Product Report
===============================================================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
===============================================================================
*/
CREATE OR REPLACE VIEW product_performance_report AS(
    WITH product_info AS (
        SELECT f.order_number, f.order_date, f.customer_key, f.sales_amount, f.quantity, f.product_key, p.product_name, p.category, p.subcategory, p.cost
        FROM fact_sales f
            LEFT JOIN products p ON p.product_key = f.product_key
        WHERE
            f.order_date IS NOT NULL
    ),
    product_aggregation AS (
        SELECT
            product_key,
            product_name,
            category,
            subcategory,
            cost,
            COUNT(DISTINCT order_number) AS total_orders,
            SUM(sales_amount) AS total_sales,
            SUM(quantity) AS total_quantity,
            ROUND(SUM(sales_amount) / NULLIF(SUM(quantity), 0)) AS Avg_selling_price,
            COUNT(DISTINCT customer_key) AS total_customers,
            MAX(order_date) AS last_sold_date,
            TIMESTAMPDIFF(MONTH,MIN(order_date),MAX(order_date)) AS lifespan
        FROM product_info
        GROUP BY
            product_key,
            product_name,
            category,
            subcategory,
            cost
    )
    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        cost,
        last_sold_date,
        TIMESTAMPDIFF(MONTH,last_sold_date,CURDATE()) AS recency,
        total_sales,
        CASE
            WHEN total_sales > 50000 THEN 'High-Performer'
            WHEN total_sales >= 10000 THEN 'Mid-Range'
            ELSE 'Low-Performer'
        END AS product_segment,
        total_customers,
        total_orders,
        total_quantity,
        avg_selling_price,
        CASE 
            WHEN total_orders = 0 THEN 0
            ELSE ROUND(total_sales / total_orders)
        END AS avg_order_revenue,
        lifespan,
        CASE
            WHEN lifespan = 0 THEN total_sales
            ELSE ROUND(total_sales / lifespan)
        END AS avg_monthly_revenue
    FROM product_aggregation
);

-- Check Report
SELECT * FROM product_performance_report;