---
title: Documentation
sidebar_position: 3
--- 

# Documentation

This document describes the two pages currently available in the TV Ratings Dashboard: **Overview** and **Daily**. 
Both pages report audience viewership and share performance for the selected season of the show, sourced from the `tv-performance.tv_analytics.ratings` BigQuery table.

---

{% tabs variant="well" full_width=false %}
    {% tab title="Overview Page" icon="trending-up" %}
    {% line_break /%} 

### Purpose
Gives a high-level snapshot of audience performance for the selected season, split between the show's daily and prime broadcasts, filterable by channel.

### Filters
- **Season**: dropdown selector (e.g. Season 14)

### Top-Level Metrics
| Metric | Description |
|---|---|
| Viewers (Daily) | The average number of individual people or households watching daily shows |
| Share (Daily 4+) | The percentage of people or television households watching daily shows at that moment |
| Viewers (Prime)| The average number of individual people or households watching prime shows |
| Share (Prime 4+) |  The percentage of people or television households watching prime shows at that moment |

### Audience Section
Evolution of audience viewership and share across the season, toggled between **Daily** and **Prime** views via a tab control.

**Weekly Audience Trend**
- Combo chart: weekly **Viewers** (bar) overlaid with weekly **Share** (line), broken out by weeks.

**Weekly Audience Trend by Channel**
- Stacked bar chart of weekly viewers, split by **TMC** and **TFX** contribution.

{% /tab %}
    {% tab title="Daily Page" icon="video" %}
    {% line_break /%}

### Purpose
Gives a focus on daily shows audience performance for the selected season, with a focus on target audience analysis.

### Filters
- **Season**: dropdown selector (e.g. Season 14)
- **Channel**: dropdown selector (e.g. TMC)
- **Target**: dropdown selector (e.g. 4+)

### Report Info Banner
The show was broadcast only on **TFX** during Season 13, so **TMC has no data for that season**.

### Top-Level Metrics
| Metric | Description |
|---|---|
| Viewers | The average number of individual people or households watching daily shows for the selected season/channel |
| Share (4+) | The percentage of people or television households watching daily shows at that moment among Total TV |
| Share (FRDA 50+) | The percentage of people or television households watching daily shows at that moment among the FRDA 50+ demographic |
| Share (25-49) | The percentage of people or television households watching daily shows at that moment among the FRDA 50+ demographic among the 25–49 demographic |

### Charts and Tables

**Daily Audience Trend**
- Area/line chart of daily viewers across the season, with a dotted **Viewers Regression Trend** line.
- A **Target** dropdown lets the user pick which audience segment (e.g. 4+) the trend is calculated against.

**Weekly Audience Share by Target** (table)
- Weekly breakdown by demographic: `4+`, `FRDA 50+`, `25-49`, `15-24`.
- Includes download and expand icons for exporting or viewing the table in more detail.

**Weekly Audience Share by Day of Week** (heatmap)
- Matrix of share values with **days of week** (Monday, Tuesday, Wednesday, Thursday, Friday, Sunday; Saturday is not shown) across the columns and **weeks of the season** down the rows.
- Color-intensity legend ranges from **2.1** (lightest) to **5.7** (darkest), indicating relative rating strength per cell.

**Weekly Audience Share Trend**
- Line chart of average weekly share, with data labels on each point (e.g. 3.1%, 2.9%, 3.7%).

**WoW Audience Share** (table)
- Week-over-week share table with an **Avg. share** column and a partially visible additional column (likely WoW point change).
{% /tab %}
{% /tabs %}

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