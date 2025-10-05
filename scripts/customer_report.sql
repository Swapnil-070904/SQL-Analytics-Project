/*
===============================================================================
Customer Report
===============================================================================
Purpose:
    - This report consolidates key customer metrics and behaviors

Highlights:
    1. Gathers essential fields such as names, ages, and transaction details.
	2. Segments customers into categories (VIP, Regular, New) and age groups.
    3. Aggregates customer-level metrics:
	   - total orders
	   - total sales
	   - total quantity purchased
	   - total products
	   - lifespan (in months)
    4. Calculates valuable KPIs:
	    - recency (months since last order)
		- average order value
		- average monthly spend
===============================================================================
*/
CREATE OR REPLACE VIEW final_customer_report AS(
    WITH details AS(
        SELECT f.order_number,f.product_key,f.order_date,f.sales_amount,f.quantity,
        c.customer_key,c.customer_number,CONCAT(c.first_name,' ',c.last_name) AS Name,
        TIMESTAMPDIFF(YEAR,c.birthdate,CURDATE()) AS Age
        FROM fact_sales f
        LEFT JOIN customers c ON c.customer_key = f.customer_key
        WHERE f.order_date IS NOT NULL
    ), customer_summary AS(
        SELECT customer_key,customer_number,Name,age,COUNT(DISTINCT order_number) AS total_orders,
        SUM(sales_amount) AS total_spends,SUM(quantity) AS total_quantity,COUNT(DISTINCT product_key) AS products_ordered,
        MAX(order_date) AS Last_order,TIMESTAMPDIFF(MONTH,MIN(order_date), MAX(order_date)) AS lifespan
        FROM details
        GROUP BY customer_key,customer_number,Name,age
    )
    SELECT customer_key,customer_number,Name,age,
        CASE 
            WHEN age < 20 THEN 'Under 20'
            WHEN age BETWEEN 20 AND 29 THEN '20-29'
            WHEN age BETWEEN 30 AND 39 THEN '30-39'
            WHEN age BETWEEN 40 AND 50 THEN '40-50'
            ELSE 'Above 50'
        END AS age_group,
        CASE 
            WHEN lifespan >= 12 AND total_spends > 5000 THEN 'VIP'
            WHEN lifespan >= 12 AND total_spends <= 5000 THEN 'Regular'
            ELSE 'New'
        END AS customer_segment,
    total_orders,total_spends,total_quantity,products_ordered,
    Last_order, TIMESTAMPDIFF(MONTH,Last_order,CURDATE()) AS recency,lifespan,
        CASE 
            WHEN total_spends = 0 THEN 0 
            ELSE ROUND(total_spends/total_orders,2)
        END AS AOV,
        CASE 
            WHEN lifespan = 0 THEN 0
            ELSE ROUND(total_spends/lifespan,2)
        END AS AVG_Monthly_Spend
    FROM customer_summary
    ORDER BY customer_key
);

-- Check Report
SELECT * FROM final_customer_report LIMIT 100;