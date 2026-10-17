-- One row per season, week and show type: which channel counts as the main broadcast (Main dashboard page).
-- Season 14: TMC is the main channel, TFX is the rebroadcast channel.
-- Season 13: TFX is the only channel broadcasting the show for that season.


select
    season_number,
    week_number,
    show_type,
    case
        when season_number = 14 then 'tmc'
        else 'tfx'
    end as primary_channel_name
from {{ ref('stg_tv_analytics__ratings') }}
group by season_number, week_number, show_type