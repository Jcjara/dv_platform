{% macro dv_hub(src_ref_name, bk_cols, hk_name, record_src=var('source_system')) %}
WITH base AS (
    SELECT {{ ', '.join(bk_cols) }}
    FROM {{ ref(src_ref_name) }}
),
keys AS (
    SELECT
        {{ ', '.join(bk_cols) }},
        {{ hk256(bk_cols) }} AS {{ hk_name }},
        CURRENT_TIMESTAMP()  AS load_dt,
        '{{ record_src }}'   AS record_src
    FROM base
)
SELECT
    {{ ', '.join(bk_cols) }},
    {{ hk_name }},
    load_dt,
    record_src
FROM keys
{% if is_incremental() %}
WHERE {{ hk_name }} NOT IN (SELECT {{ hk_name }} FROM {{ this }})
{% endif %}
{% endmacro %}
