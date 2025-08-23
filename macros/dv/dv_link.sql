{% macro dv_link(src_ref_name, keys, link_hk_name='link_hk', record_src=var('source_system')) %}
{% set all_bk_cols = [] %}
{% for k in keys %}{% do all_bk_cols.extend(k['cols']) %}{% endfor %}

WITH base AS (
    SELECT {{ ', '.join(all_bk_cols) }}
    FROM {{ ref(src_ref_name) }}
),
keys_cte AS (
    SELECT
        {{ ', '.join(all_bk_cols) }}{% for k in keys %}
        {% if k.get('hk') %}, {{ hk256(k['cols']) }} AS {{ k['hk'] }}{% endif %}
        {% endfor %},
        {{ hk256(all_bk_cols) }} AS {{ link_hk_name }},
        CURRENT_TIMESTAMP()      AS load_dt,
        '{{ record_src }}'       AS record_src
    FROM base
)
SELECT
    {{ link_hk_name }}{% for k in keys %}{% if k.get('hk') %}, {{ k['hk'] }}{% endif %}{% endfor %},
    load_dt,
    record_src
FROM keys_cte
{% if is_incremental() %}
WHERE {{ link_hk_name }} NOT IN (SELECT {{ link_hk_name }} FROM {{ this }})
{% endif %}
{% endmacro %}
