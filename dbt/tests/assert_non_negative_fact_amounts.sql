-- Singular test: ensure no negative prices, taxes, revenues, or quantities exist in fct_transaction_orders
SELECT
    transaction_order_id,
    transaction_nk,
    quantity,
    unit_price,
    tax_amount,
    net_revenue,
    gross_revenue
FROM {{ ref('fct_transaction_orders') }}
WHERE unit_price < 0
   OR tax_amount < 0
   OR quantity < 0
   OR net_revenue < 0
   OR gross_revenue < 0
