{% macro mask_placekey(column_name) %}
    CASE 
        WHEN {{ column_name }} IS NULL THEN NULL
        ELSE REGEXP_REPLACE(placekey, '[-@][0-9a-zA-Z]+-[0-9a-zA-Z]+[-@]', '-xxxxxxx-xxx-')
    END
{% endmacro %}


