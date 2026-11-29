with 
daily as (

    select
        rating_id,
        season_number,
        week_number,
        air_date,
        channel_name,
        show_type,
        ceil(num_viewers / 100) * 100 as num_viewers
        
    from {{ ref('fct_ratings') }}
)

select
    *,
    avg(num_viewers) over w
    + safe_divide(
        covar_pop(num_viewers, unix_date(air_date)) over w,
        var_pop(unix_date(air_date)) over w
      ) * (unix_date(air_date) - avg(unix_date(air_date)) over w) as viewers_trend
from daily
window w as (partition by season_number, channel_name, show_type)