{{ config(materialized='view') }}

SELECT
    CAST(DATE_TRUNC('month', transaction_date) AS DATE) AS sales_month,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE quantity > 0) AS completed_orders,
    COUNT(DISTINCT customer_nk) AS distinct_customers,
    SUM(quantity) AS total_units_sold,
    SUM(net_revenue) AS total_net_revenue,
    SUM(tax_amount) AS total_tax_amount,
    SUM(gross_revenue) AS total_gross_revenue,
    ROUND(AVG(gross_revenue) FILTER (WHERE quantity > 0), 2) AS avg_order_value
FROM {{ ref('fct_transaction_orders') }}
GROUP BY 1
ORDER BY 1
