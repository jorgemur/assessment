SELECT
    CAST(REPLACE(UPPER(TRIM(transaction_id)), 'T', '') AS INTEGER) AS transaction_nk,
    CAST(CAST(TRIM(customer_id) AS NUMERIC) AS INTEGER) AS customer_nk,
    {{ parse_date('transaction_date') }} AS transaction_date,
    CAST(REPLACE(UPPER(TRIM(product_id)), 'P', '') AS INTEGER) AS product_nk,
    TRIM(product_name) AS product_name,
    CAST(CAST(TRIM(quantity) AS NUMERIC) AS INTEGER) AS quantity,
    {{ parse_numeric_or_word('price') }} AS unit_price,
    {{ parse_numeric_or_word('tax') }} AS tax_amount
FROM {{ source('raw', 'customer_transactions') }}
