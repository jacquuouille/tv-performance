{# Reprocess a rolling window of recent partitions to capture late corrections. #}

{% set lookback_days = var('ratings_lookback_days', 7) %}
{% set partitions_to_replace = [] %}
{% for i in range(lookback_days + 1) %}
    {% do partitions_to_replace.append('date_sub(current_date(), interval ' ~ i ~ ' day)') %}
{% endfor %}

{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    partition_by={'field': 'air_date', 'data_type': 'date', 'granularity': 'day'},
    partitions=partitions_to_replace,
    on_schema_change='append_new_columns'
) }}

select
    r.rating_id,
    r.season_number,
    r.week_number,
    r.air_date,
    r.channel_name,
    coalesce(r.channel_name = p.primary_channel_name, false) as is_primary_channel,
    r.show_type,
    r.show_part_number,
    r.num_viewers,
    r.pct_rating_total,
    r.pct_rating_frda50,
    r.pct_rating_2549,
    r.pct_rating_1524,
    r.pct_rating_1534

from {{ ref('stg_tv_analytics__ratings') }} r 
left join {{ ref('int_primary_channel') }} as p
    on r.season_number = p.season_number
    and r.week_number = p.week_number
    and r.show_type = p.show_type

{% if is_incremental() %}
where r.air_date >= date_sub(current_date(), interval {{ lookback_days }} month)
{% endif %}