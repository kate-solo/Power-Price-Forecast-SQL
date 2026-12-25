-- Wind onshore, wind offshore and solar.
select technology_key, technology, group_name from {{ ref('technology') }}
