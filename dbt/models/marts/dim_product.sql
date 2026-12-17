SELECT DISTINCT
    -- Primary Key
    {{ dbt_utils.generate_surrogate_key([
        'product_nk'
    ]) }} AS dim_product_id,

    -- Natural Key
    product_nk,

    -- Attributes
    product_name
FROM {{ ref('stg_customer_transactions') }}
WHERE product_nk IS NOT NULL
ORDER BY product_nk
