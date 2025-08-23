{% macro dv_sat_select(src_ref_name, hk_cols, attrs, hk_name='parent_hk', record_src=var('source_system')) %}
SELECT
    {{ hk256(hk_cols) }} AS {{ hk_name }}{% if attrs and attrs|length > 0 %},
    {{ ', '.join(attrs) }}{% endif %},
    '{{ record_src }}'   AS record_src
FROM {{ ref(src_ref_name) }}
{% endmacro %}
