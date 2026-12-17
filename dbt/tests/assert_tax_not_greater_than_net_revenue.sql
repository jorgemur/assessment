-- Singular test: ensure transaction tax_amount never exceeds net_revenue on positive-revenue orders
SELECT
    transaction_order_id,
    transaction_nk,
    net_revenue,
    tax_amount
FROM {{ ref('fct_transaction_orders') }}
WHERE net_revenue > 0
  AND tax_amount > net_revenue
