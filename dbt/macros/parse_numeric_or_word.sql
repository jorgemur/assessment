{% macro parse_numeric_or_word(column_name) -%}
    CASE
        WHEN {{ column_name }} IS NULL THEN NULL
        WHEN TRIM({{ column_name }}) ~ '^[0-9]+(\.[0-9]+)?$'
            THEN CAST(TRIM({{ column_name }}) AS NUMERIC(12, 2))
        WHEN LOWER(TRIM({{ column_name }})) = 'two hundred'
            THEN CAST(200.00 AS NUMERIC(12, 2))
        WHEN LOWER(TRIM({{ column_name }})) = 'fifteen'
            THEN CAST(15.00 AS NUMERIC(12, 2))
        ELSE NULL
    END
{%- endmacro %}
