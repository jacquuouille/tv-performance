---
title: Documentation
sidebar_position: 4
--- 

# Documentation

This document describes the two pages currently available in the TV Ratings Dashboard Evidence dashboard: **Overview** and **Daily**. 
Both pages report ratings and audience performance for the selected season of the tracked French TV show, sourced from the `tv-performance.tv_analytics.ratings` BigQuery table.

---

{% tabs variant="well" full_width=false %}
    {% tab title="Overview Page" icon="trending-up" %}
    {% line_break /%} 

### Purpose
Gives a high-level snapshot of ratings performance for the selected season, split between the show's daily and prime broadcasts, filterable by channel.

### Filters
- **Season** — dropdown selector (e.g. Season 14)

### Top-Level Metrics
| Metric | Description |
|---|---|
| Daily Viewers | Total viewers for the daily broadcast |
| Daily Ratings 4+ | Audience rating among all viewers aged 4 and up, daily broadcast |
| Prime Viewers | Total viewers for the prime-time broadcast |
| Prime Ratings 4+ | Audience rating among all viewers aged 4 and up, prime broadcast |

### Audience Section
Evolution of audience viewership and ratings across the season, toggled between **Daily** and **Prime** views via a tab control.

**Daily Audience Performance**
- Combo chart: weekly **Viewers** (bar) overlaid with weekly **Ratings** (line), broken out by `Week 1`, `Week 2`, etc.
- Note under the chart title flags a channel discontinuity: the show aired on **TMC** for the current season but on **TFX** for Season 13 — a reminder that channel comparisons across seasons need this context.

**Daily Audience Performance by Channel**
- Stacked bar chart of weekly viewers, split by **TMC** and **TFX** contribution.

> **Known issue:** Both charts on this page currently show a "No BigQuery datasets configured" warning, indicating the warehouse connection needs at least one dataset added under warehouse settings to enable schema introspection.

---
{% /tab %}
    {% tab title="Daily Page" icon="video" %}
    {% line_break /%}

### Purpose
A more granular, day-by-day breakdown of ratings performance for the selected season, filterable by channel.

### Filters
- **Season** — dropdown selector (e.g. Season 14)
- **Channel** — dropdown selector (e.g. TMC)
- **Target** (audience segment used for the main trend chart) — e.g. 4+

### Report Info Banner
A static note clarifies a data availability quirk: the show was broadcast only on **TFX** during Season 13, so **TMC has no data for that season**. This mirrors the note on the Overview page and is important context for anyone filtering by channel across seasons.

### Top-Level Metrics
| Metric | Description |
|---|---|
| Viewers | Total viewers for the selected season/channel |
| Ratings 4+ | Rating among viewers aged 4+ |
| Ratings FRDA 50+ | Rating among the FRDA 50+ demographic (French housewife-under-50 equivalent panel segment) |
| Ratings 25-49 | Rating among the 25–49 demographic |

### Charts and Tables

**Daily Audience Over the Season**
- Area/line chart of daily viewers across the season, with a dotted **Viewers Trend** line.
- A **Target** dropdown lets the user pick which audience segment (e.g. 4+) the trend is calculated against.

**Daily Audience Profile Over the Season** (table)
- Weekly breakdown by demographic: `4+`, `FRDA 50+`, `25-49`, `15-24`.
- Some cells are blank (e.g. `15-24` for weeks 1 and 3), indicating no data recorded for that segment/week combination.
- Includes download and expand icons for exporting or viewing the table in more detail.

**Daily Ratings by Day of Week Over the Season** (heatmap)
- Matrix of ratings values with **Season Week** across the columns and **day of week** (Monday, Tuesday, Wednesday, Thursday, Friday, Sunday — note Saturday is not shown) down the rows.
- Color-intensity legend ranges from **2.1** (lightest) to **5.7** (darkest), indicating relative rating strength per cell.

**Avg. Daily Ratings Over the Season**
- Line chart of average weekly ratings, with data labels on each point (e.g. 3.1%, 2.9%, 3.7%).

**WoW Ratings** (table)
- Week-over-week ratings table with an **Avg. Ratings** column and a partially visible additional column (likely WoW point change), currently obscured by the same "No BigQuery datasets configured" warning seen on the Overview page.

> **Known issue:** As on the Overview page, at least one chart/table on this page is affected by the missing BigQuery dataset configuration warning.    
    {% /tab %}
{% /tabs %}