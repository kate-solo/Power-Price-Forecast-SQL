-- The system table and the technology table must hold the same energy.
select * from (select sum(actual_mwh) a, sum(error_mwh) e from {{ ref('fct_generation') }}) g,
              (select sum(actual_mwh) a, sum(net_error_mwh) e from {{ ref('fct_system_hour') }}) s
where abs(g.a - s.a) > 1 or abs(g.e - s.e) > 1
