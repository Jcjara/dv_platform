{% macro hk256(cols) %}
    -- Hash key as lowercase hex string (Snowflake-safe, stable)
    TO_VARCHAR(
      SHA2(
        MD5(
          TO_VARCHAR(
            ARRAY_TO_STRING(
              ARRAY_CONSTRUCT({{ cols | map('string') | join(',') }}),
              '||'
            )
          )
        ),
        256
      )
    )
{% endmacro %}
