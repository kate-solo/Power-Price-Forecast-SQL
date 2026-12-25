{# Hours Germany is ahead of UTC: 2 from the last Sunday in March 01:00 UTC to the last Sunday in October 01:00 UTC, else 1. #}
{% macro berlin_offset(ts) %}
    case when {{ ts }} >= {{ last_sunday(ts, 3) }} and {{ ts }} < {{ last_sunday(ts, 10) }} then 2 else 1 end
{% endmacro %}

{% macro last_sunday(ts, month) %}
    (make_date(year({{ ts }}), {{ month }}, 31) - dayofweek(make_date(year({{ ts }}), {{ month }}, 31))::int)::timestamp + interval 1 hour
{% endmacro %}
