{{ config(materialized='view') }}

SELECT
    customer_nk,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE quantity > 0) AS completed_orders,
    COUNT(DISTINCT dim_product_id) AS distinct_products_purchased,
    SUM(quantity) AS total_units_purchased,
    SUM(net_revenue) AS total_net_revenue,
    SUM(tax_amount) AS total_tax_amount,
    SUM(gross_revenue) AS total_gross_revenue,
    ROUND(AVG(gross_revenue) FILTER (WHERE quantity > 0), 2) AS avg_order_value,
    MIN(transaction_date) AS first_order_date,
    MAX(transaction_date) AS last_order_date
FROM {{ ref('fct_transaction_orders') }}
WHERE customer_nk IS NOT NULL
GROUP BY customer_nk
ORDER BY customer_nk
