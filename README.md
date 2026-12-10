# Andrew Wrona

**Senior Servicing Analyst, SunStrong Management · Houston, TX**
**Senior Financial Analyst | Business Performance & FP&A Analytics**

## About me

I'm a data analyst with 5+ years of experience turning raw data into actionable insights for leadership and operational strategy — SQL, Python, and Excel, with a focus on business intelligence, data modeling, and predictive analytics. Most of my work lives in solar loan servicing: collections, revenue operations, and billing, where I automate manual reporting and build the dashboards, queries, and logic that decisions rest on.

Right now I'm a Senior Servicing Analyst at SunStrong Management. Before that I was a Senior Collections Analyst at Sunnova (through the transition to SunStrong), and a Workforce Analyst at PFS Group. I keep coming back to the same kind of problem: the answer is buried in data nobody can query cleanly, and the fix is a query, a pipeline, or a dashboard that makes it obvious.

### What I'm doing now

Five projects from my day job in servicing and collections — each one started with a question nobody could answer quickly:

- **[Autopay Enrollment Trends](projects/autopay-enrollment-trend/case-study.md)** — Autopay status was a stale field with no history behind it, so I rebuilt account-level enrollment history out of free-text servicing notes and daily snapshots. Now enrollment trends are real numbers across ~300,000 accounts, and they feed securitization decisions and investor reporting.
- **[First Payment Default Dashboard](projects/first-payment-default-dashboard/case-study.md)** — I track each onboarding batch from boarding through first payment: who's paying, who's not, autopay vs. not, and how long late payers take. About 7,000 accounts, refreshed daily.
- **[Agent Performance Dashboard](projects/agent-performance-dashboard/case-study.md)** — We had call data but no simple way to see productivity by agent, queue, and call type without counting by hand. I built a dropdown-driven dashboard over 16,927 calls, so now it's a selection instead of a manual count.
- **[Concord Billed vs. Collected by System](projects/concord-billed-vs-collected-by-system/case-study.md)** — Finance needed billed vs. collected by system for a month, and the account-level version double counted accounts parked in non-billing dispositions. I rewrote the query to return one row per system, using each account's disposition on the charge's due date.
- **[Collections Team Daily Performance Dashboard](projects/collections-team-daily-performance-dashboard/case-study.md)** — Management had no daily read on agent calls, status usage, or occupancy, so I built a self-refreshing dashboard over Amazon Connect data in Snowflake. The weekly 1–2 hour manual pull is now zero; daily numbers are ready the moment the page opens.

### Before SunStrong

- At Sunnova, automated Salesforce report extraction and transformation using Python, eliminating 8–10 hours per week of manual reporting, and designed and owned Power BI dashboards tracking portfolio health, delinquency, roll rates, and performance across 4,000+ active payment plans.
- At PFS Group, designed utilization strategies that contributed to a 30% year-over-year increase in payments.

## Projects

Work that shows the thinking, not just the résumé. Each project is a real problem from servicing, collections, and revenue operations — what was broken, what I built, and what changed because of it.

| Project | What it does | Stack |
|---|---|---|
| [Autopay Enrollment Trends](projects/autopay-enrollment-trend/case-study.md) | Reconstructs account-level autopay enrollment history from free-text servicing notes, so enrollment trends can be reported, securitization decisions can rest on real data, and newly unenrolled customers can be targeted. ~300k accounts, daily, history back to Nov 2025. | Snowflake SQL |
| [First Payment Default Dashboard](projects/first-payment-default-dashboard/case-study.md) | Tracks each onboarding batch from boarding through first payment — payer rate, non-payers, autopay split, and average days to payment, by batch. ~7,000 accounts, runs daily; payer rate 23% → 32% as of Oct 31, 2026. | Excel / VBA · Salesforce |
| [Agent Performance Dashboard](projects/agent-performance-dashboard/case-study.md) | Dropdown-driven view of call volume and handle time by agent, queue, and call type, plus a weekly view so totals tie out. | Excel / VBA · Snowflake SQL · Amazon Connect |
| [Concord Billed vs. Collected by System](projects/concord-billed-vs-collected-by-system/case-study.md) | Rolls billed vs. collected up to one row per system for any month, excluding charges from accounts parked in non-billing dispositions. ~300k accounts a month. | Snowflake SQL |
| [Collections Team Daily Performance Dashboard](projects/collections-team-daily-performance-dashboard/case-study.md) | Self-refreshing daily view of Collections agent call activity, status time, and occupancy (Active %), with prior-period comparisons and Excel extracts. Replaced a weekly 1–2 hour manual pull; 240 minutes saved a month. | Snowflake SQL · Amazon Connect data · Web dashboard |

## Structure

```
projects/
  autopay-enrollment-trend/
    case-study.md                  # Problem, approach, how it works, impact
    sql/autopay_enrollment_trend.sql
    sample-output-illustrative.csv # Output format (illustrative figures, not real data)
```

Every project follows the same shape: the problem in plain language, the approach, the actual code or analysis, and the measurable impact. No real customer or account data appears anywhere; table names are shown without schema qualifiers.

## Stack

**Data & statistics:** SQL (Snowflake) · Python (pandas) · R · Statistics · Data Modeling · Predictive Analytics · Revenue Modeling · VBA/Macro Development
**Visualization & BI:** Power BI · Tableau · Excel · KPI Design · Roll Rate Analysis · Cross-Functional Reporting
**Tools & infrastructure:** AWS · Snowflake · Salesforce · Amazon Connect · HTML/Web-Based Tooling · APIs

## Education

**Loras College — Dubuque, IA.** Bachelor of Arts in Finance and Business Administration (May 2019). Minors: Data Analytics and Management Information Systems.

## Contact

- GitHub: https://github.com/sawrona
- LinkedIn: https://www.linkedin.com/in/andrew-wrona/
- Email: ajwrona97@gmail.com
