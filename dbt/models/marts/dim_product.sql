/*
Note: Depending on the warehouse and SCD needs, you could use QUALIFY or DISTINCT directly.
Using dbt_utils.deduplicate is the most idiomatic dbt approach: it stays warehouse-agnostic
and compiles to PostgreSQL's `DISTINCT ON (product_nk)` under the hood.
*/
WITH deduplicated_products AS (
    {{ dbt_utils.deduplicate(
        relation=ref('stg_customer_transactions'),
        partition_by='product_nk',
        order_by='transaction_date DESC, transaction_nk DESC'
    ) }}
)

SELECT
    -- Primary Key
    {{ dbt_utils.generate_surrogate_key([
        'product_nk'
    ]) }} AS dim_product_id,

    -- Natural Key
    product_nk,

    -- Attributes
    product_name
FROM deduplicated_products
WHERE product_nk IS NOT NULL
ORDER BY product_nk
