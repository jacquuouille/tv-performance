with 
source as (

    select 
        source.show_season,
        source.show_week,
        source.date,
        source.channel,
        source.show_type,
        source.show_part,
        source.views, 
        source.ratings,  
        source.ratings_frda50, 
        source.rating_2549,  
        source.ratings_1524,  
        source.ratings1534  
    
    from {{ source('tv_analytics', 'ratings') }} as source

),


renamed as (

    select
        show_season as season_number,
        show_week as week_number,
        date as air_date,
        lower(trim(channel)) as channel_name,
        lower(trim(show_type)) as show_type,
        show_part as show_part_number,
        views as num_viewers,
        ratings as pct_rating_total,
        ratings_frda50 as pct_rating_frda50,
        rating_2549 as pct_rating_2549,
        ratings_1524 as pct_rating_1524,
        ratings1534 as pct_rating_1534

    from source

),

keyed as (

    select
        {{ dbt_utils.generate_surrogate_key([
           'season_number', 'week_number', 'air_date', 'channel_name', 'show_type', 'show_part_number'
        ]) }} as rating_id,
        *

    from renamed

)

select * from keyed