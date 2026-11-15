-- The 4+ share in the mart must equal pct_rating_total in fct_ratings, per season and show type.

with 
reporting as (
    select 
        season_number
        , show_type
        , avg(audience_share) as share
    from {{ ref('rpt_ratings_by_target') }}
    where target = '4+'
    group by 1, 2
)
, source as (
    select 
        season_number
        , show_type
        , avg(pct_rating_total) / 100 as share
    from {{ ref('fct_ratings') }}
    where pct_rating_total is not null
    group by 1, 2
)

select 
    r.season_number
    , r.show_type
    , r.share as mart_share
    , s.share as source_share
from reporting r
full outer join source s 
    on r.season_number = s.season_number 
    and r.show_type = s.show_type
where 
    r.share is null 
    or s.share is null 
    or abs(r.share - s.share) > 0.00001