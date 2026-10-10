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
    cluster_by=['channel_name', 'show_id'],
    on_schema_change='append_new_columns'
) }}

select
    rating_id,
    show_id,
    show_name,
    season_number,
    week_number,
    air_date,
    channel_name,
    show_type,
    show_part_number,
    num_viewers,
    pct_rating_total,
    pct_rating_frda50,
    pct_rating_2549,
    pct_rating_1524,
    pct_rating_1534

from {{ ref('stg_tv_analytics__ratings') }}

{% if is_incremental() %}
where air_date >= date_sub(current_date(), interval {{ lookback_days }} day)
{% endif %}