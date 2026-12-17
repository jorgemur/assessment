{% macro parse_date(column_name) -%}
    CASE
        WHEN {{ column_name }} IS NULL THEN NULL
        WHEN LENGTH(SPLIT_PART(TRIM({{ column_name }}), '-', 1)) = 4
            THEN TO_DATE(TRIM({{ column_name }}), 'YYYY-MM-DD')
        ELSE TO_DATE(TRIM({{ column_name }}), 'DD-MM-YYYY')
    END
{%- endmacro %}
