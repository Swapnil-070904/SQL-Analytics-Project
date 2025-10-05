/*
===============================================================================
Cumulative Analysis
===============================================================================
Purpose:
- To calculate running totals or moving averages for key metrics.
- To track performance over time cumulatively.
- Useful for growth analysis or identifying long-term trends.
*/
SELECT
    order_date,
    total_sales,
    SUM(total_sales) OVER (
        PARTITION BY
            YEAR(order_date)
        ORDER BY order_date
    ) AS Running_total,
    average_sales,
    ROUND(
        AVG(average_sales) OVER (
            PARTITION BY
                YEAR(order_date)
            ORDER BY order_date
        ),
        2
    ) AS Moving_average
FROM (
        SELECT
            CAST(
                DATE_FORMAT(order_date, '%Y-%m-01') AS DATE
            ) AS order_date, SUM(sales_amount) AS total_sales, ROUND(AVG(sales_amount), 2) AS average_sales
        FROM fact_sales
        WHERE
            order_date IS NOT NULL
        GROUP BY
            1
    ) AS monthly_sales;