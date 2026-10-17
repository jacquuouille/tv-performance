---
title: Analysis
sidebar_position: 4
--- 

# Agent Analytics

{% callout type="info"%} 
Built with Evidence's Analytics Agent, which answers questions and builds insights using the knowledge in this Evidence project. [More info](https://evidence.dev/product/analytics-agent)
{% /callout %}  

{% accordion %}
  ...
{% /accordion %}

# Secret Story: Viewership Performance & Share Audience Comparison

Because the two seasons didn’t air at the same time and on the same channel, **audience share** gives us the fairest picture of how each performed and it tells a different story.

## Season 14 (TMC) opens softer but overtakes Season 13 (TFX) as the run progresses

The effect is strongest in Prime, where audience share went from 24% below Season 13 in weeks 1–5 to 24% above it in weeks 6–9. Daily followed the same pattern with smaller gaps.

| Slot | Period | Season 13 (TFX) avg. share | Season 14 (TMC) avg. share | Change |
|---|---|---|---|---|
| Daily | Weeks 1–5 | 3.3% | 3.1% | −8% |
| Daily | Weeks 6–9 | 3.4% | 3.6% | +7% |
| Prime | Weeks 1–5 | 3.6% | 2.8% | −24% |
| Prime | Weeks 6–9 | 3.4% | 4.3% | +24% |

```sql weekly_share_prime
SELECT
  week_number,
  CASE WHEN channel_name='tfx' AND EXTRACT(YEAR FROM air_date)=2025 THEN 'Season 13 (TFX)'
       WHEN channel_name='tmc' THEN 'Season 14 (TMC)' END AS season,
  AVG(pct_rating_total)/100 AS avg_share
FROM tv_analytics.fct_ratings
WHERE show_type = 'prime'
  AND ((channel_name='tfx' AND EXTRACT(YEAR FROM air_date)=2025) OR channel_name='tmc')
GROUP BY 1,2
ORDER BY 1,2
```
{% line_chart data="weekly_share_prime" x="week_number" y="avg_share" series="season" y_fmt="pct1" title="Prime episodes: weekly audience share, Season 13 vs. Season 14" /%}

```sql weekly_share_daily
SELECT
  week_number,
  CASE WHEN channel_name='tfx' AND EXTRACT(YEAR FROM air_date)=2025 THEN 'Season 13 (TFX)'
       WHEN channel_name='tmc' THEN 'Season 14 (TMC)' END AS season,
  AVG(pct_rating_total)/100 AS avg_share
FROM tv_analytics.fct_ratings
WHERE show_type = 'daily'
  AND ((channel_name='tfx' AND EXTRACT(YEAR FROM air_date)=2025) OR channel_name='tmc')
GROUP BY 1,2
ORDER BY 1,2
```
{% line_chart data="weekly_share_daily" x="week_number" y="avg_share" series="season" y_fmt="pct1" title="Daily episodes: weekly audience share, Season 13 vs. Season 14" /%}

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