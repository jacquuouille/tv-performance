# 📺 TV Ratings Analytics Engineering Pipeline: dbt, BigQuery, Python & Evidence Core

**An end-to-end analytics engineering pipeline**: 
- **Automated data ingestion**
- **Layered dbt modelling**
- **Governed metrics layer** 
- **Code-based dashboard**

Daily TV ratings are loaded into **BigQuery** by a scheduled **Cloud Function**, modelled with dbt, defined once in a **metrics semantic layer**, and served through an **Evidence Core** dashboard, with the whole workflow orchestrated and tested through **GitHub Actions**.


[![dbt CI](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)](#-ci--cd)
[![dbt](https://img.shields.io/badge/dbt-BigQuery-FF694B?logo=dbt&logoColor=white)](#-stage-2-dbt-project)
[![Evidence](https://img.shields.io/badge/Dashboard-Evidence%20Core-fefae0)](#-stage-3-dashboard--semantic-layer)

👉 Access the dashboard: [Link](https://tv-performance.vercel.app)  

> [!NOTE]
> ID: tvadmin
> PWD: NLfCphXFPpRoVJXPRmQsQVGiapjB20I0

---

## 🎯 Why this project

I wanted a production-grade analytics stack that one person can own and operate: no manual uploads, no unversioned SQL, no dashboard logic hidden in a BI tool. 

**Every layer is code, tested, scheduled and monitored.**

What it demonstrates:

- **Automated ingestion** into a cloud warehouse (Google Cloud Platform)
- **Layered dbt modelling** with tests, incremental strategies and documented lineage
- **A governed metrics layer** so KPIs are defined once and reused across dashboard pages
- **Dashboards-as-code** with Evidence Core, deployed automatically after each dbt run
- **CI/CD and alerting** end to end (dbt build → Evidence validation → deploy → Slack)

---

## 🏗 Architecture

**The use case**: measuring TV performance **daily**. 
- The ratings are out online every day at 9am, and **the pipeline runs every day so the dashboard always shows the latest data** 


```mermaid
flowchart LR
    subgraph Source
        GS[Google Sheet<br/>daily TV ratings]
    end

    subgraph Ingestion["Ingestion (GCP, europe-west1)"]
        CS[Cloud Scheduler] -->|HTTP trigger| CF[Cloud Function<br/>sync-tv-ratings]
        GS --> CF
        CF -->|Parquet| GCS[(GCS bucket<br/>latest/ + dated archive/)]
        CF -->|load job| RAW[(BigQuery<br/>tv_analytics.ratings<br/>RAW)]
    end

    subgraph dbt["dbt project (BigQuery)"]
        RAW --> STG[stg_*<br/>staging views]
        STG --> INT[int_*<br/>intermediate logic]
        INT --> MART[fct_* / dim_*<br/>marts]
    end

    subgraph BI["Evidence Core"]
        MART --> SEM[Metrics semantic layer<br/>metrics/*.yml]
        SEM --> DASH[Dashboard pages<br/>Overview · Daily · ...]
    end

    GH[GitHub Actions] -.->|dbt build + tests| dbt
    GH -.->|validate + deploy| BI
    GH -.->|alerts| SL[Slack]
```

**Flow in one sentence:** Sheet → Cloud Function → Parquet in GCS + raw table in BigQuery → dbt (stg → int → marts) → semantic metrics → Evidence dashboard, with GitHub Actions running and monitoring everything.

> [!IMPORTANT]
> I did not have access to an official TV audience data feed, only the ratings that are made public each day. With a proper feed, there would be no manual step at all, unlike what I did: pasting those figures into a Google Sheet. Rather than let that limit the project, I turned it into an opportunity to **automate the whole ingestion process**, which is why a lightweight sheet sits at the start of the pipeline. 

## 🧰 Tech stack

| Layer | Tooling |
|---|---|
| Source | Google Sheets |
| Ingestion | Google Cloud Functions (Python), Cloud Scheduler |
| Storage | Google Cloud Storage (Parquet), BigQuery (raw) |
| Transformation | dbt Core + `dbt_utils` on BigQuery |
| Semantic layer | Evidence Core metrics definitions (YAML) |
| Dashboard | Evidence Core, deployed on Vercel |
| CI/CD | GitHub Actions |
| Alerting | Slack notifications |
| Auth | GCP service account (secrets stored in GitHub) |

---

## 📁 Repository structure

> Adjust to match the repo as it stands today.

```text
tv-performance/
├── cloud_function/          # Ingestion: Sheet → Parquet → GCS → BigQuery
│   ├── main.py
│   └── requirements.txt
├── models/
│   ├── staging/             # stg_*: clean, rename, cast (views)
│   ├── intermediate/        # int_*: business logic, reusable joins
│   └── marts/               # fct_* / dim_*: analytics-ready tables
├── macros/
├── tests/
├── pages/                   # Evidence dashboard pages (.md)
├── metrics/                 # Semantic layer (e.g. tv_ratings.yml)
├── connection.yaml          # Evidence → BigQuery connection
├── dbt_project.yml
├── packages.yml
├── Dockerfile.vercel        # Evidence Core container for Vercel
└── .github/workflows/       # dbt CI, Evidence validate, deploy
```

---

## 🔌 Stage 1: Ingestion (Google Sheets → GCS → BigQuery)

A scheduled ingestion layer replaces what used to be a manual CSV upload script.

1. **Cloud Scheduler** triggers the `sync-tv-ratings` Cloud Function on a daily schedule (9 AM).
2. The **Cloud Function** reads the Google Sheet directly through the Sheets API.
3. Data is written as **Parquet** to **GCS**, in two places:
   - `latest/`: the current snapshot, always overwritten
   - a **dated archive folder**: an immutable history of every load
4. The Parquet file is **loaded into BigQuery** (`tv_analytics.ratings`), which acts as the **raw source** for dbt.

**Why Parquet + GCS?** It keeps a replayable archive of every load, and BigQuery ingests it natively with schema preserved.

**Why not Airflow / Cloud Composer?** A single-owner, single-source, daily pipeline doesn't justify an orchestrator. Scheduler + Cloud Function is cheaper, simpler and easier to debug.

---

## 🔧 Stage 2: dbt project

The dbt project turns the raw table into trusted, analytics-ready marts through clearly separated layers.

```text
 raw (BigQuery source)  →  staging  →  intermediate  →  marts
 tv_analytics.ratings      stg_*        int_*           fct_* / dim_*
```

### Layers

| Layer | Prefix | Materialization | Responsibility |
|---|---|---|---|
| **Source** | - | BigQuery table | Raw load from the Cloud Function, declared in `sources.yml` |
| **Staging** | `stg_` | view | 1:1 with source; rename, cast types, light cleaning; no business logic |
| **Intermediate** | `int_` | view / ephemeral | Reusable business logic, e.g. `int_primary_channel` selects the main broadcast channel per season / week / show type, with a rebroadcast fallback |
| **Marts** | `fct_` / `dim_` | table / incremental | Consumption-ready models that feed the dashboard, e.g. `fct_ratings` and `fct_ratings_by_target` (ratings unpivoted by target audience with an `is_primary_channel` flag) |

### Key engineering patterns

- **Incremental `merge`** on the main fact model with a **7-day reprocessing window**, so late corrections are picked up without a full refresh
- **Data tests** declared in YAML: `unique`, `not_null`, `accepted_values`, relationships and `dbt_utils` integrity tests
- **Source freshness and documentation** via `sources.yml` and model descriptions
- **Consistent naming** and one-directional lineage (`source → stg → int → mart`) 

---

## 📊 Stage 3: Dashboard & Semantic Layer

The dashboard is built with **Evidence Core**, code-based, version-controlled and deployed automatically.

### Metrics semantic layer

KPIs are defined **once** in YAML under `metrics/` (e.g. `metrics/tv_ratings.yml`) on top of the dbt marts, and reused across every page, so **everyone gets the same numbers**. This keeps definitions consistent and removes copy-pasted SQL from the dashboard.

```yaml
metrics:
  daily_viewers:
    sql: avg(num_viewers)
    fmt: num0k
    label: Viewers
    description: Average viewers per rating observation for the selected date, season, channel, and show type.

  daily_viewers_trend:
    sql: avg(viewers_trend)
    fmt: num0k
    label: Viewers Regression Trend
    description: Regression-based trend in average viewers over time, used to show the underlying direction of audience performance.
```

### Pages

- **Overview**: headline KPIs, trend over time, dual-axis bar/line charts.
- **Daily**: day-level performance drill-down

Evidence queries BigQuery at build time, so the published site is fast, static and cheap to host.

<table>
  <tr>
    <td width="50%">
      <img src="assets/dashboard_overview.png" width="100%" />
    </td>
    <td width="50%">
      <img src="assets/dashboard_daily.png" width="100%" />
    </td>
  </tr>
</table>

### Access and security
When the hosted dashboard is opened for the first time, it asks for a login before showing anything. The dashboard sits behind Vercel's Deployment Protection, using Vercel Authentication: **only people with an authorised Vercel account can open it**.

<table>
  <tr>
    <td width="55%">
      <img src="assets/access_security.jpeg" alt="Access" width="400">
    </td>
    <td valign="top">
      <b>🔐 Demo access</b><br><br>
      <b>ID:</b> <code>tvadmin</code><br>
      <b>Password:</b> <code>NLfCphXFPpRoVJXPRmQsQVGiapjB20I0</code><br><br>
    </td>
  </tr>
</table>

### Deployment

Evidence Core runs from a container image (`Dockerfile.vercel`) deployed to **Vercel**. Connection credentials are passed through `EVIDENCE_SOURCE__*` environment variables derived from the GCP service account secret.

[LinkedIn](https://www.linkedin.com/in/jacques-hervochon-27448898)

### Evidence Agent

> [!NOTE]
> Evidence Studio only, not part of Evidence Core

This analysis was built with Evidence's Analytics Agent, which answers questions and builds insights from the knowledge in an Evidence project: its reports, dashboards and definitions.

By prompting the agent, I compared audience performance between this season and last year, with the agent computing the comparison from the project's data rather than me writing it by hand.

---

## 🔁 CI / CD

To ensure data quality and prevent broken transformations from being merged, the project includes **GitHub Actions CI** that automatically validates changes on every pull request and push to the main branch. 

If any model or test fails, the GitHub Action fails and the pull request is flagged before being merged.

Everything runs on **GitHub Actions**:

| Workflow | Trigger | What it does |
|---|---|---|
| `dbt_stg_ci` | Daily schedule / push | Runs `dbt build` (models + tests) against BigQuery, posts result to Slack |
| `evidence_ci` | After dbt build succeeds | Runs `evidence validate` to catch broken queries / pages, notifies Slack |
| `evidence_deploy.yml` | `workflow_run` after dbt completes | Rebuilds and deploys the dashboard so it always reflects the latest marts |

<table>
  <tr>
    <td width="50%">
      <img src="assets/dbt_build_ci.png" width="100%" />
    </td>
    <td width="50%">
      <img src="assets/all_checks_ci.png" width="100%" />
    </td>
  </tr>
</table>

```text
Daily schedule → dbt build + tests → evidence validate → deploy → Slack alerts
```

---

### 🔔 Slack alerts

The pipeline reports to Slack, so a problem is visible the moment it happens instead of when someone opens the dashboard.

- **dbt build:** the result of the daily run (models and tests) is posted to a Slack channel, success or failure.
- **Evidence validation and deploy:** a notification is sent when the dashboard checks or deployment fail, so a broken page never goes unnoticed.
- **How it is wired:** GitHub Actions posts to a Slack incoming webhook, stored as a GitHub secret (see [GitHub secrets required](#github-secrets-required)).

<table>
  <tr>
    <td width="50%">
      <img src="assets/dbt_alerts.png" width="100%" />
    </td>
    <td width="50%">
      <img src="assets/evidence_alerts.png" width="100%" />
    </td>
  </tr>
</table>

---

## 🧭 Next steps 
 
- [ ] **Implement the pipeline in Airflow** to learn it and to prepare for a larger setup. Today Cloud Scheduler and GitHub Actions cover a single source and one daily schedule at very low cost, so Airflow is not needed yet.  
- [ ] **Use an official feed or API** if access ever becomes available, for example through Airbyte, an open-source tool with ready-made connectors that load data from APIs and files into BigQuery on a schedule, which would replace the sheet and Cloud Function step while the rest of the stack stays unchanged.  
- [ ] **A "today's row exists" check** before the models run, to stop a stale dashboard from looking up to date.
- [ ] **Clean up old Vercel container images** after each deploy, so the free-plan image limit is never reached again.

### 4. Dashboard

- [ ] **Embed the dashboard** in another site or portal. The access login would then appear inside the embed, so the access model and the page's framing settings need to be decided first.
- [ ] **v2 pages** built on `int_primary_channel` and `fct_ratings_by_target`.
- [ ] **Expand the metrics layer** with additional audience-target metrics.
- [ ] **Publish the dbt docs** alongside the dashboard.
- [ ] **Agent analytics:** moving to Evidence Studio would allow the Evidence Agent, which is not available in Evidence Core.


## 👨‍💻 Author

Jacques Hervochon 
**Jacques Hervochon** · Senior Data Analyst | Analytics Engineer

🟦 [LinkedIn](https://www.linkedin.com/in/jacques-hervochon-27448898) |
🔗 [Portfolio](https://jacqueshervochon.carrd.co/#) |
📆 [Book a call](https://calendly.com/jacqueshervochon/30min)

## 📄 License

This project is licensed under the MIT License.