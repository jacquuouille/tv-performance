---
title: Analysis
sidebar_position: 5
--- 

# Secret Story: Ratings Performance & Audience Skew

A reach-adjusted comparison of Secret Story's two tracked seasons — Season 13 on TFX and Season 14 on TMC — using audience share rather than raw viewer counts.

## Season 14 (TMC) opens softer but overtakes Season 13 (TFX) as the run progresses

Raw viewer counts aren't a fair season-over-season comparison here, since TFX and TMC don't reach the same size audience — a straight viewer-count gap conflates channel reach with the show's actual pull. Audience share (the percentage of everyone watching TV at that moment who tuned into Secret Story) controls for that, and it tells a different story: **Season 14 starts behind Season 13 but closes ahead of it**, and the reversal is clearest in prime.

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

Both formats follow the same arc: Season 14 trails through roughly the first five weeks, then pulls even and ahead from week 6 on. The effect is stronger in prime (a 24-point swing from a 24% deficit to a 24% lead) than in daily (an 8% deficit narrowing to a 7% lead), but the direction is consistent — this reads as a season that builds momentum, not one that's fading against its predecessor.

**Bottom line:** on a like-for-like, reach-adjusted basis, Season 14 is not underperforming Season 13 — it is a slower-building season that ends up ahead, particularly in prime.