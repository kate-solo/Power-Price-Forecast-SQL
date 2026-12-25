{# Same slicer choices for both fact tables. The technology slicer does not reach the net (wind plus solar) table. #}
{% macro powerbi_filter(a, has_technology) %}
    case f.filter_name
        when 'Total' then true
        when 'Year = 2025' then {{ a }}.year = 2025
        when 'Season = Winter' then {{ a }}.season = 'Winter'
        when 'Time block = 18-21' then {{ a }}.time_block = '18-21'
        when 'Technology = Solar' then {% if has_technology %}{{ a }}.technology = 'Solar'{% else %}false{% endif %}
        when 'Year = 2024 and Season = Summer' then {{ a }}.year = 2024 and {{ a }}.season = 'Summer'
    end
{% endmacro %}
