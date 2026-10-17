---
title: Overview
sidebar_position: 1
---

# TV Ratings Overview
Track viewership and share across the season, for daily and prime shows (**linear TV**, not streaming).

{% accordion %}
  ...
{% /accordion %}

```sql season_options
    select distinct season_number 
    from tv_analytics.fct_ratings 
```

{% dropdown 
    id="season_filter" 
    data="season_options" 
    value_column="season_number" 
    title="Season"
    initial_value=14
    icon="play"
    width=32
/%}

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
    metric="daily_avg_viewers_primary_channel"
    where="season_number = CAST({{season_filter.selected}} AS INT64)"
    fmt="num0"
    info="Only TMC for season 14"
    text_size="3xl"
/%}

{% big_value
    metric="daily_avg_rating_4plus_primary_channel"
    where="season_number = CAST({{season_filter.selected}} AS INT64)"
    fmt="pct1"
    info="Only TMC for season 14"
    text_size="3xl"
/%}

{% big_value  
    metric="prime_avg_viewers_primary_channel"
    where="season_number = CAST({{season_filter.selected}} AS INT64)"
    fmt="num0"
    text_size="3xl"
/%}

{% big_value
    metric="prime_avg_rating_4plus_primary_channel"
    where="season_number = CAST({{season_filter.selected}} AS INT64)"
    fmt="pct1"
    text_size="3xl"
/%}

{% tabs variant="well" full_width=true %}
    {% tab title="Daily" icon="trending-up" %}
    {% line_break /%}
     {% combo_chart 
        x="week_number"
        x_fmt="num0"
        x_axis_options={
            title = "Week"
            label_wrap=true
        }
        y2_fmt="pct0"
        where="season_number = CAST({{season_filter.selected}} AS INT64)"
        title="Weekly Audience Trend"
        subtitle="TMC only for season 14, TFX for season 13"
        height=400
        chart_options={ 
            color_palette=["#a4b8fc", "#1117267d"] 
        }
        echarts_series_options={
            symbol="circle"
            symbolSize=9
            lineStyle={ 
                width=3 
            }
        }
    %}
        {% bar
            metric="daily_avg_viewers_primary_channel"
            data_labels={ 
                position="above" 
                fmt="num0k" 
                show_overlap=false 
            }
            echarts_options={ 
                barWidth="100%"
            }
        /%}
        {% line
        metric="daily_avg_rating_4plus_primary_channel"
        axis="y2"
        data_labels={ 
            position="above" 
            fmt="pct1" 
            show_overlap=false 
        }
        echarts_options={
            symbol="circle"
            symbolSize=10
            lineStyle={
                width=3
                color="#1117267d"
            }
            itemStyle={
                opacity=1
                color="#ffffff"
                borderColor="#1117267d"
                borderWidth=2
            }
        }
    /%}
    {% /combo_chart %}

{% line_break /%}
    {% bar_chart
        metric="daily_avg_viewers"
        x="week_number"
        x_fmt="num0"
        x_axis_options={ 
            title = "Week"
        }
        y_fmt="num0k"
        series="upper(channel_name)"
        where="season_number = CAST({{season_filter.selected}} AS INT64) and show_type != 'prime'"
        title="Weekly Audience Trend by Channel"
        series_order=["TMC", "TFX"]
        height=400
        data_labels={ 
            position="middle" 
            fmt="num0k" 
            show_overlap=false 
        }
        chart_options={ 
            color_palette=["#a4b8fc", "#111726ae"] 
        }
        tooltip_fields=[{ 
            value="sum(avg(num_viewers)) over (partition by week_number)" 
            label="Total" fmt="num0k" 
        }]
    /%}
{% /tab %}

{% tab title="Prime" icon="video" %}
{% line_break /%}
    {% combo_chart 
        x="week_number"
        x_fmt="num0"
        x_axis_options={ 
            title = "Week"
        }
        where="season_number = CAST({{season_filter.selected}} AS INT64) and week_number > 1"
        y2_fmt="pct0"
        title="Weekly Audience Trend"
        subtitle="Average across episode (parts 1 & 2)"
        height=400
        chart_options={ 
            color_palette=["#a4b8fc", "#1117267d"] 
        }
        echarts_series_options={
            symbol="circle"
            symbolSize=9
            lineStyle={ 
                width=3 
            }
        }
    %}
        {% bar
            metric="prime_avg_viewers_primary_channel"
            data_labels={ 
                position="above" 
                fmt="num0k" 
                show_overlap=false 
            }
        /%}
        {% line
            metric="prime_avg_rating_4plus_primary_channel"
            axis="y2"
            data_labels={ 
                position="above" 
                fmt="pct1" 
                show_overlap=false 
            }
            echarts_options={
                symbol="circle"
                symbolSize=10
                lineStyle={
                    width=3
                    color="#1117267d"
                }
                itemStyle={
                    opacity=1
                        color="#ffffff"
                borderColor="#1117267d"
                    borderWidth=2
                }
            }
        /%}
    {% /combo_chart %}
    {% line_break /%}
    {% bar_chart
        metric="prime_avg_viewers"
        x="week_label"
        x_axis_options={ 
            title = "Week"
        }
        y_fmt="num0k"
        series="show_part"
        stacked=false
        x_sort="data"
        where="season_number = CAST({{season_filter.selected}} AS INT64) and week_number > 1"
        title="Weekly Audience Trend by Show Part"
        subtitle="Parts 1 vs. 2"
        height=400
        data_labels={ 
            position="above" fmt="num0k" 
        }
        chart_options={ 
            color_palette=["#a4b8fc", "#111726be"] 
        }
    /%}
{% /tab %}
{% /tabs %}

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