-- No airing may disappear on the way from fct_ratings to the reporting tables.
select 
    f.rating_id
    , 'missing_in_rpt_ratings_by_target' as reason
from {{ ref('fct_ratings') }} as f
left join {{ ref('rpt_ratings_by_target') }} as t
    on f.rating_id = t.rating_id 
    and t.target = '4+'
where 
    f.pct_rating_total is not null 
    and t.rating_id is null

union all

select 
    f.rating_id
    , 'missing_in_rpt_daily_viewers' as reason
from {{ ref('fct_ratings') }} as f
left join {{ ref('rpt_daily_viewers') }} as d on f.rating_id = d.rating_id
where 
    d.rating_id is null