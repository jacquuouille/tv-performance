{{ config(materialized='table') }}

with 
ratings as (

    select * from {{ ref('fct_ratings') }}

),

unpivoted as (

    select
        rating_id,
        season_number,
        week_number,
        air_date,
        channel_name,
        show_type,
        show_part_number,
        target,
        num_viewers,
        rating_pct
    from ratings
    unpivot (
        rating_pct for target in (
            pct_rating_total  as '4+',
            pct_rating_frda50 as 'FRDA 50+',
            pct_rating_2549   as '25-49',
            pct_rating_1524   as '15-24',
            pct_rating_1534   as '15-34'
        )
    )
)

select
    u.rating_id,
    u.season_number,
    u.week_number,
    u.air_date,
    u.channel_name,
    u.show_type,
    u.show_part_number,
    u.channel_name = p.primary_channel_name as is_primary_channel,
    u.target,
    u.num_viewers,
    u.rating_pct / 100 as audience_share
from unpivoted as u
left join {{ ref('int_primary_channel') }} as p
    on u.season_number = p.season_number
    and u.week_number = p.week_number
    and u.show_type = p.show_type