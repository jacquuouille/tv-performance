---
title: Daily
sidebar_position: 2
--- 

# TV Ratings: Daily Shows
Track daily viewership and share for daily shows for the selected season (**linear TV**, not streaming).

{% callout type="info" title="Report Info"%} 
- The show was broadcast only on TFX during Season 13. TMC has no data for this season.
- Only the 4+ audience data is available for TFX during Season 14.
{% /callout %}

```sql season_options
    select distinct season_number 
    from tv_analytics.fct_ratings 
```

```sql channel_listing
    select distinct upper(channel_name) as channel_name
    from tv_analytics.fct_ratings
    where channel_name != 'tf1'
```

{% row card=false width=66 %}
    {% dropdown 
        id="season_filter" 
        data="season_options" 
        value_column="season_number" 
        title="Season"
        initial_value=14
        icon="play"
        width=25
    /%}
    {% dropdown 
        id="channel_filter" 
        data="channel_listing" 
        value_column="channel_name" 
        title="Channel"
        initial_value="TMC"
        icon="users"
        width=25
    /%}
{% /row %}

## Audience KPIs

{% details
    title="Metric Definitions"
    open=false
    open_mobile=false
%}

**Viewers**: Number of individual people or households watching a program.

**Share**: Percentage of television households that are viewing a particular program during a given time period.

{% /details %}

{% big_value  
    metric="daily_avg_viewers"
    where="season_number = CAST({{season_filter.selected}} AS INT64) and upper(channel_name) = {{channel_filter.selected}}"
    fmt="num0"
    text_size="3xl"
/%}

{% big_value
    metric="daily_avg_rating_4plus"
    where="season_number = CAST({{season_filter.selected}} AS INT64) and upper(channel_name) = {{channel_filter.selected}}"
    fmt="pct1"
    text_size="3xl"
/%}

{% big_value
    metric="daily_avg_rating_frda_50plus"
    where="season_number = CAST({{season_filter.selected}} AS INT64) and upper(channel_name) = {{channel_filter.selected}}"
    fmt="pct1"
    text_size="3xl"
/%}

{% big_value
    metric="daily_avg_rating_25_49"
    where="season_number = CAST({{season_filter.selected}} AS INT64) and upper(channel_name) = {{channel_filter.selected}}"
    fmt="pct1"
    text_size="3xl"
/%}

```sql daily_average_viewers_with_regression_trend 
    with daily as (
        select
            air_date
            , week_number 
            , concat(cast(format_date('%u', air_date) as int64), '. ', format_date('%A', air_date)) as day_of_week
            , cast(ceil(num_viewers / 100) * 100 as int64) as viewers
        from tv_analytics.fct_ratings
        where
            show_type != 'prime'
            and season_number = cast({{season_filter}} as int64)
            and upper(channel_name) = {{channel_filter}}
    )
    , regression as (
        select
            avg(viewers) as avg_viewers
            , avg(unix_date(air_date)) as avg_date
            , covar_pop(viewers, unix_date(air_date))
                / var_pop(unix_date(air_date)) as slope
        from daily
    )

    select
        d.air_date 
        , d.week_number 
        , d.day_of_week 
        , d.viewers
        , r.avg_viewers + r.slope * (unix_date(d.air_date) - r.avg_date) as viewers_trend
    from daily d
    cross join regression r 
    order by d.air_date
```

{% row card=false width=100 %}
    {% combo_chart
        data="daily_average_viewers_with_regression_trend"
        x="air_date"
        date_grain="day"
        height=318
        chart_options={
            color_palette=["#a4b8fc", "#21252eae"]
        } 
        title="Daily Audience Trend"
    %}
        {% area
            y="viewers"
            options={
                gradient=true
            }
        /%}
        {% line
            y="viewers_trend"
            options={
                width=1
                type="dotted"
            }
        /%}
    {% /combo_chart %}
    {% table
        title="Weekly Audience Share by Target"
        info="Only 4+ is available for TFX in Season 14"
        where="season_number = CAST({{season_filter.selected}} AS INT64) and upper(channel_name) = {{channel_filter.selected}}"
        width=35
        %}
        {% dimension
            value="week_number"
            fmt="num0"
            sort="asc"
        /%}
        {% measure
            metric="daily_avg_rating_4plus"
            viz="color"
            title="4+"
            color_options={
            color_scale=["#e7ebf8", "#c2cffa", "#afc0f6", "#a4b8fc"]
            }
        /%}
        {% measure
            metric="daily_avg_rating_frda_50plus"
            viz="color"
            title="FRDA 50+"
            color_options={
            color_scale=["#e7ebf8", "#c2cffa", "#afc0f6", "#a4b8fc"]
            }
        /%}
        {% measure
            metric="daily_avg_rating_25_49"
            viz="color"
            title="25-49"
            color_options={
            color_scale=["#e7ebf8", "#c2cffa", "#afc0f6", "#a4b8fc"]
            }
        /%}
        {% measure
            metric="daily_avg_rating_15_24"
            viz="color"
            title="15-24"
            color_options={
            color_scale=["#e7ebf8", "#c2cffa", "#afc0f6", "#a4b8fc"]
            }
        /%}
        {% measure
            metric="daily_avg_rating_15_34"
            viz="color"
            title="15-34"
            color_options={
            color_scale=["#e7ebf8", "#c2cffa", "#afc0f6", "#a4b8fc"]
            }
        /%}
    {% /table %}
{% /row %}

{% accordion %}
  ...
{% /accordion %}

## Target Audience Trends Analysis
#### Choose a target audience, then spot which days and weeks perform best. 

{% accordion %}
  ...
{% /accordion %}

```sql targets_listing
    select
      distinct target
    from 
        tv_analytics.fct_ratings
    unpivot (
        rating for target in (
            pct_rating_total as '4+',
            pct_rating_frda50 as 'FRDA 50+',
            pct_rating_2549 as '25-49',
            pct_rating_1524 as '15-24',
            pct_rating_1534 as '15-34'
        )
    )
    where 
        show_type != 'prime'
        and season_number = cast({{season_filter}} as int64)
        and target in ('4+', 'FRDA 50+', '25-49')
```

{% dropdown 
    id="target_filter" 
    data="targets_listing" 
    value_column="target" 
    title="Target" 
    initial_value="25-49"
    icon="users"
    width=25
    info="Only 4+ is available for TFX in Season 14"
/%}

```sql wod_ratings
    with
    pivot_target as ( 
        select
            *
        from 
            tv_analytics.fct_ratings
        unpivot (
            rating for target in (
                pct_rating_total as '4+',
                pct_rating_frda50 as 'FRDA 50+',
                pct_rating_2549 as '25-49',
                pct_rating_1524 as '15-24',
                pct_rating_1534 as '15-34'
            )
        )
        where 
            show_type != 'prime'
            and season_number = cast({{season_filter}} as int64)
            and upper(channel_name) = {{channel_filter}}
    )

    select
        week_number
        , concat(cast(format_date('%u', air_date) as int64), '. ', format_date('%A', air_date)) as day_of_week
        , avg(rating) as avg_ratings
    from 
        pivot_target
    where 
        target = {{target_filter}}
    group by 
        1, 2
```

{% heatmap
    data="wod_ratings"
    x="day_of_week"
    x_sort="asc"
    y="week_number"
    y_sort="asc"
    value="avg_ratings"
    value_fmt="num1"
    chart_options={
        color_scale = ["#f7fafc", "#a4b8fc"]
    }
    title="Weekly Audience Share by Day of Week"
    subtitle="Each row represents one week of the season"
    height=700
/%} 

```sql wow_ratings
    with
    pivot_target as ( 
        select
            *
        from tv_analytics.fct_ratings
        unpivot (
            rating for target in (
                pct_rating_total as '4+',
                pct_rating_frda50 as 'FRDA 50+',
                pct_rating_2549 as '25-49',
                pct_rating_1524 as '15-24',
                pct_rating_1534 as '15-34'
            )
        )
        where 
            show_type != 'prime'
            and season_number = cast({{season_filter}} as int64)
            and upper(channel_name) = {{channel_filter}}
    )
    , ratings as (
        select
            week_number 
            , round(
                avg(rating), 1
            ) / 100 as avg_ratings
        from 
            pivot_target
        where 
            target = {{target_filter}}
        group by
            1
    )
    , lag_wod_ratings as ( 
        select 
            *
            , lag(avg_ratings) over(order by week_number) as lag_avg_ratings
        from 
            ratings
    )

    select 
        *
        , coalesce(100.0*(avg_ratings - lag_avg_ratings), 0) as wow_pts
    from
        lag_wod_ratings
```

{% row card=false width=100 %}

{% line_chart
    data="wow_ratings"
    x="week_number"
    x_fmt="num0"
    x_axis_options={
        title = "Season Week"
        title_position = "side"
}
    y="avg_ratings"
    y_axis_options={
        title = "Share"
    }
    y_fmt="pct1"
    title="Weekly Audience Share Trend"
    height=333
    width=65
    data_labels={
        position="above"
        fmt="pct1"
        size=12
        color="#111726"
    }
    echarts_series_options={
        symbol="circle"
        symbolSize=10
        itemStyle={
            opacity=1
            color="#fffff"
            borderColor="#a4b8fc"
            borderWidth=2
        }
        lineStyle={
            width=3
            color="#a4b8fc"
        }
    }
/%}

{% table
  data="wow_ratings"
  width=15
  title="WoW Audience Share"
%}
  {% dimension
        value="week_number"
        title="Season Week"
        fmt="num0"
        sort="asc"
  /%}
  {% measure
        value="avg_ratings"
        fmt="pct1"
        viz="color"
        title="Share"
        color_options={
        color_scale=["#e7ebf8", "#c2cffa", "#afc0f6", "#a4b8fc"]
        }
  /%}
  {% measure
    value="wow_pts"
    title="WoW (points)"
    fmt="num1"
    viz="delta"
  /%}
{% /table %}

{% /row %}

{% accordion %}
  ...
{% /accordion %}

{% accordion %}
  ...
{% /accordion %}

{% accordion %}
  ...
{% /accordion %}

{% row card=false align="center" %}
    {% link_button
        url="https://www.linkedin.com/in/jacques-hervochon-27448898"
        title="Connect with me on LinkedIn"
        new_tab=true
        variant="primary"
    /%} 
    {% link_button
        url="https://www.linkedin.com/in/jacques-hervochon-27448898"
        title="Jacques Hervochon · Senior Data Analyst | Analytics Engineer · © 2026"
        new_tab=true
        variant="default"
    /%} 
{% /row %}