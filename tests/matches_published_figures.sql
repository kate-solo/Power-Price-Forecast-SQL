-- Yearly output within 1% and price-hour counts exactly equal to the regulator's press release.
{{ config(tags=['full_data']) }}
select * from {{ ref('check_against_published') }} where not matches
