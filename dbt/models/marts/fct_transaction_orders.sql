{{
    config(
        materialized='incremental',
        unique_key='transaction_order_id',
        incremental_strategy='merge'
    )
}}

SELECT
    -- Primary Key
    {{ dbt_utils.generate_surrogate_key([
        'transaction_nk'
    ]) }} AS transaction_order_id,

    -- Natural Key
    transaction_nk,

    -- Foreign Keys
    {{ dbt_utils.generate_surrogate_key([
        'product_nk'
    ]) }} AS dim_product_id,

    -- Degenerate Dimensions
    customer_nk,

    -- Attributes
    transaction_date,

    -- Measures
    COALESCE(quantity, 0) AS quantity,
    COALESCE(unit_price, 0.00) AS unit_price,
    COALESCE(tax_amount, 0.00) AS tax_amount,
    ROUND(COALESCE(quantity, 0) * COALESCE(unit_price, 0.00), 2) AS net_revenue,
    ROUND((COALESCE(quantity, 0) * COALESCE(unit_price, 0.00)) + COALESCE(tax_amount, 0.00), 2) AS gross_revenue
FROM {{ ref('stg_customer_transactions') }}
{% if is_incremental() %}
WHERE transaction_date >= (
    SELECT COALESCE(MAX(transaction_date), DATE '1900-01-01')
    FROM {{ this }}
)
{% endif %}
