# Data Analytics Engineering Project: dbt, BigQuery, Evidence, Python

An end-to-end, code-first analytics pipeline for exploring the audience performance of a television programm, covering automated data ingestion, transformation, and BI reporting. 

### 📌 1. Project Overview

The repository combines a **BigQuery-backed dbt** transformation pipeline with an **Evidence** dashboard for interactive reporting:

- Extract and load data to **Cloud Storage** via a **Cloud Function**, saving both a latest file and a date-stamped archive.
- Load the dated CSV from the Cloud Storage into **BigQuery**
- Transform data into analytics-ready table using **dbt**, and ingested into **BigQuery**.
- Visualize data in **Evidence** through interactive dashboard

### 📂 2. Repository Structure

```
├── .github/
│   └── workflows/                     # CI/CD workflows for dbt builds, data quality tests, and Evidence validation.
│       ├── dbt_ci.yml
│       └── evidence_ci.yml
├── cloud_function/                    # Google Cloud Function for ingesting TV ratings data into BigQuery
│   └── main.py                        
├── metrics/.                          # Centralized definitions of reusable metrics for Evidence reports and visualizations.
│   ├── tv_daily_viewers.yml
│   └── tv_ratings.yml            
├── models/                            # dbt transformation layer, organized into staging, intermediate, and reporting models.
│   ├── staging/                       # Standardizes raw source data and declares source metadata and quality checks.
│   │   ├── _tv_analytics__sources.yml
│   │   └── stg_tv_analytics__ratings.sql
│   ├── intermediate/                  # Contains reusable transformation logic that supports downstream fact models.
│   │   ├── int_primary_channel.sql
│   │   └── int__models.yml
│   └── marts/                         # Publishes analytics-ready models for reporting and dashboard consumption.
│       ├── facts/                     # Stores detailed fact models at the individual airing level.
│       │   └── fct_ratings.sql
│       ├── reporting/                 # Provides aggregated and reshaped datasets optimized for dashboard analysis.
│       │   ├── rpt_daily_viewers.sql
│       │   └── rpt_ratings_by_target.sql
│       └── _marts__models.yml
├── pages/                             # Evidence dashboard pages, including their content, analyses, and visualizations.
│   ├── home.md
│   ├── daily.md
│   ├── analysis.md
│   ├── documentation.md
│   └── theme.yaml
├── tests/                             # Custom SQL assertions for validating consistency across analytical models.
│   ├── assert_every_airing_reaches_the_dashboard_tables.sql
│   ├── assert_every_airing_has_4plus_row.sql
│   └── assert_rpt_4plus_share_matches_fct.sql
├── connection.yaml                    # Configures Evidence's connection to the BigQuery analytics dataset.
├── dbt_project.yml                    # Defines dbt project settings, model configurations, and materialization defaults.
├── packages.yml                       # Declares external dbt packages required by the transformation project.
├── evidence.config.yaml               # Configures the Evidence project and its build and development behavior.
└── Dockerfile.vercel                  # Defines the container image used to build or serve the Evidence application on Vercel.
```

### 🧱 3. Data model

## Data model

| Model | Layer | Materialization | Grain (one row per…) | Key | Built from | Purpose |
|---|---|---|---|---|---|---|
| `ratings` | Source | table (raw) | show, air date, show type and part | n/a | Cloud Function load | Raw daily ratings loaded from the Google Sheet |
| `stg_tv_analytics__ratings` | Staging | view | show, air date, show type and part | `show_id`, `air_date`, `show_type`, `show_part_number` | `ratings` | Renames and cleans columns, lowercases channel and show type |
| `int_primary_channel` | Intermediate | view | season, week and show type | `season_number`, `week_number`, `show_type` | `stg_tv_analytics__ratings` | Defines which channel is the main broadcast (TMC in Season 14, otherwise TFX) |
| `fct_ratings` | Mart | incremental table | airing | `rating_id` | `stg_tv_analytics__ratings` | Fact table of viewers and ratings, with a rolling 7-day reprocessing window |
| `rpt_ratings_by_target` | Reporting | table | airing and target audience | `rating_id`, `target` | `fct_ratings`, `int_primary_channel` | Audience share by target, with the main-channel flag, for filters, heatmap and week-over-week charts |
| `rpt_daily_viewers` | Reporting | table | airing | `rating_id` | `fct_ratings` | Daily viewers with a regression trend line, for the Daily Audience Trend chart |

### ☑️ 4. Data Quality

- 3.1. **Generic tests**: to validate business rules

    - ```unique```
    - ```not_null```
    - ```relationships```
    - ```accepted_values```
    - ```dbt_utils.accepted_range```

- 3.2. **Grain integrity tests**: to detect duplicates

```
  tests:
    - dbt_utils.unique_combination_of_columns:
        arguments:
          combination_of_columns: [season_number, week_number, show_type, air_date, channel_name, show_part_number]
```

- 3.3. **Singular tests**: to detect business logic errors. The root tests/ directory includes checks intended to ensure that:
  - Each qualifying airing appears in the reporting tables.
  - Every airing has the expected 4+ reporting row when applicable.
  - The 4+ share in the reporting table matches the corresponding fact-model value.



### ⚙️ 4. Continous Integration

To ensure data quality and prevent broken transformations from being merged, the project includes a **GitHub Actions CI pipeline** that automatically validates dbt changes on every pull request and push to the main branch.

- **dbt Build**: `(.github/workflows/dbt_ci.yml)`: 
  - Runs on every push and pull request to `main`, daily at 09:00 UTC, and on demand
  - Pull requests build into a separate `dbt_ci` dataset; scheduled and main runs build into production
  - Steps: `dbt deps` → `dbt debug` → `dbt build` (models and tests)
  - Sends a **Slack message** on success or failure, and always removes the credentials file

- **Evidence CI**: `(.github/workflows/dbt_ci.yml)`
  - Runs `evidence validate` after the daily dbt build to catch broken pages or metric definitions, with Slack notifications


If any model or test fails, the GitHub Action fails and the pull request is flagged before being merged.

<table>
  <tr>
    <td width="50%">
      <img src="screenshots/ci_1.png" width="100%" />
    </td>
    <td width="50%">
      <img src="screenshots/ci_2.png" width="100%" />
    </td>
  </tr>
</table>

### 📈 5. Building the BI tool with Evidence Core
> Evidence Core is an open source framework for building data products with SQL - things like reports, decision-support tools, and embedded dashboards. It's a code-driven alternative to drag-and-drop BI tools.

I chose Evidence because it **combines the flexibility of a code-first analytics platform with the usability of a modern and intuitive user interface**:
- On the backend, Evidence integrates with my dbt project and BigQuery environment. **Updates can be implemented and deployed quickly while remaining aligned with the underlying data models**.
- On the frontend, Evidence **offers a clean and engaging user experience that goes beyond traditional drag-and-drop dashboards**. This approach makes insights more accessible, encourages exploration, and helps foster a stronger data-driven culture among users.

**Business logic is defined once as reusable metrics in YAML** (metrics/), then referenced by charts, KPI cards and tables across the pages.

### 📊 6. Dashboarding

| Page | What it shows |
|---|---|
| **Overview** | Season filter; KPI cards for viewers and 4+ share (daily and prime); weekly audience trend (viewers as bars, share as a line); weekly viewers by channel and by show part |
| **Daily** | Season, channel and target filters; KPI cards; daily audience trend with a regression line; weekly share by target; heatmap of share by day of week; week-over-week share trend and table |
| **Documentation** | Describes each page, its filters and its metrics |

ℹ️ The dashboard is deployed on Vercel from a container image (`Dockerfile.vercel`).

![Dashboard](screenshots/dashboard_overview.png)

In the meantime, while the application is being deployed, feel free to explore the dashboard through the video below.
- [Short-Term Rental Analytics Dashboard with Evidence](https://www.youtube.com/watch?v=VMr9iqVzLl4)

### ↗️ 7. Future Improvements

- Schedule dbt models for automated runs
- Automate data ingestion from Inside Airbnb (e.g., with Airflow)
- Integrate Evidence into the organization’s project to incorporate testing within the GitHub CI workflow.
- Embed the application for direct access and demonstration purposes.

### 🛠️ 8. Technology Stack
- dbt, SQL, GitHub, Evidence, VS Code

### 📚 9. Data Source
- [InsideAirbnb.com](https://insideairbnb.com) 

### 👨‍💻 10. Author
- **Jacques Hervochon** 
🟦 [LinkedIn](https://www.linkedin.com/in/jacques-hervochon-27448898) |
🔗 [Portfolio](https://jacqueshervochon.carrd.co/#) |
📆 [Book a call](https://calendly.com/jacqueshervochon/30min)

### 📄 11. License 
This project is licensed under the MIT License.
