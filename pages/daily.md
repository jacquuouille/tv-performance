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

**Viewers**: The average number of individual people or households watching a program.

**Share**: The percentage of people or television households watching the program TV at that moment.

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

{% row card=false width=100 %}
    {% combo_chart
        x="air_date"
        date_grain="day"
        where="season_number = CAST({{season_filter.selected}} AS INT64) and show_type != 'prime' and upper(channel_name) = {{channel_filter.selected}}"
        height=318
        chart_options={
         color_palette=["#a4b8fc", "#21252eae"]
        }
        title="Daily Audience Trend"
    %}
        {% area
            metric="daily_viewers"
            options={ gradient=true }
        /%}
        {% line
            metric="daily_viewers_trend"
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
   select distinct target
   from tv_analytics.rpt_ratings_by_target
   where target in ('4+', 'FRDA 50+', '25-49')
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

{% heatmap
    metric="daily_avg_share_by_target"
    x="day_of_week"
    x_sort="asc"
    y="week_number"
    y_sort="asc"
    where="season_number = CAST({{season_filter.selected}} AS INT64) and upper(channel_name) = {{channel_filter.selected}} and target = {{target_filter.selected}}"
    chart_options={
        color_scale = ["#ffffff", "#f1f4ff", "#d6dffe", "#a4b8fc"]
    }
    title="Weekly Audience Share by Day of Week"
    subtitle="Each row represents one week of the season"
    height=700
/%}

```sql wow_ratings
    with ratings as (
        select
            week_number
            , round(avg(audience_share), 3) as avg_ratings
        from tv_analytics.fct_ratings_by_target
        where
            show_type != 'prime'
            and season_number = cast({{season_filter}} as int64)
            and upper(channel_name) = {{channel_filter}}
            and target = {{target_filter}}
        group by 1
    )
    , lag_ratings as (
        select
            *
            , lag(avg_ratings) over (order by week_number) as lag_avg_ratings
        from ratings
    )

    select
        *
        , coalesce(100.0 * (avg_ratings - lag_avg_ratings), 0) as wow_pts
    from lag_ratings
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