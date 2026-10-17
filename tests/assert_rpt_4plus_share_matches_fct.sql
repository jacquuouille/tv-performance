-- The 4+ share in the mart must equal pct_rating_total in fct_ratings, per season and show type.
with m as (
    select 
        season_number
        , show_type
        , avg(audience_share) as share
    from {{ ref('rpt_ratings_by_target') }}
    where target = '4+'
    group by 1, 2
)
, s as (
    select 
        season_number
        , show_type
        , avg(pct_rating_total) / 100 as share
    from {{ ref('fct_ratings') }}
    where pct_rating_total is not null
    group by 1, 2
)
select 
    season_number
    , show_type
    , m.share as mart_share
    , s.share as source_share
from m full 
outer join s using (season_number, show_type)
where 
    m.share is null 
    or s.share is null 
    or abs(m.share - s.share) > 0.00001