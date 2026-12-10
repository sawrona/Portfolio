# Collections Team Daily Performance Dashboard

**Role:** Senior Servicing Analyst — solar loan servicing
**Stack:** Snowflake SQL · Amazon Connect data · Web dashboard (AI-assisted build)
**Status:** Shipped / handed off

A self-refreshing dashboard of Collections agent call activity, status time, and occupancy — daily numbers ready the moment the page opens, no manual pull.

## The problem

Management wanted a day-to-day read on what Collections agents were doing — calls, status usage, and occupancy — and a way to report on daily activity. Without that data, there was nothing to back up accountability conversations, and status misuse or low production only surfaced at month-end, too late to correct.

## What I built

A shared Collections team dashboard that reads Amazon Connect data from Snowflake and refreshes each time someone opens it, with no manual pull. It has three tabs:

- **Daily summary:** KPI tiles for the selected time range, each compared with the equal-length period before it — total, dialer, manual outbound and inbound calls, missed dialer calls, calls with talk time, talk time, after-call work (ACW) time, active share of logged-in time, and average first call (Central). Two charts (calls per day by type, and active vs. non-active hours per day) and a By agent table. Time-range and agent filters apply across the whole page, and clicking an agent filters everything to that person.
- **Status detail:** one row per agent, day, and status (on contact, idle, off-call work, meeting, training, lunch, break, other), with time in hh:mm:ss.
- **Call detail:** one row per call over the last 35 days, with start and end in Central, agent, call type, queue, talk, hold, ACW, and disconnect reason.

Outputs are the on-screen numbers for the daily team post, plus Excel extracts: "Extract Yesterday's Performance" exports the By agent table for the most recent day with data (ignoring filters, never including today), and each detail tab has its own Extract to Excel button.

## How it works

1. **Two day definitions.** The contact platform's day boundary is the Eastern calendar day, but first-call time is more useful in Central. Days are grouped by Eastern date and only the first-call timestamp is converted to Central. "Today" is excluded because it's incomplete.
2. **One person, two logins.** Some agents appear under both a legacy email login and a Salesforce login. The query combines them by name so each person is one row.
3. **Counting calls.** Dialer calls are campaign contacts that connected to an agent; manual outbound is every dial an agent placed, including roughly 1 in 5 that never connected; inbound is inbound contacts. Transfer legs are excluded so nothing is double counted, and "connected calls" counts only calls with talk time above zero.
4. **Active vs. non-active.** Active is on contact + idle + off-call work + meeting + training; non-active is lunch + break + other. The two add up to logged-in time, and their ratio is the Active % / occupancy read.
5. **Data-quality flag.** Some agent-days have calls logged but zero on-contact time, because the agent dialed while parked in a custom status. The query flags those days, and the Active % math leaves them out instead of counting them as zero.
6. **Joining the feeds.** Calls and status time come from different tables, so the query uses a full outer join — a day with status time but no calls, or the reverse, still shows up.
7. **Prior-period comparison.** The page works out the equal-length window just before the selection and shows percent change, only when that much history exists.
8. **"Extract Yesterday" ignores the filters.** It finds the latest date with calls in the data and builds the table from that day — on a Monday it picks Friday instead of an empty Sunday.
9. **Excel export without a library.** With no spreadsheet library available, the page writes the .xlsx itself and formats durations as real Excel times.

Data comes from three Amazon Connect tables in Snowflake — FACT_CONTACT, DIM_AGENT, and AGENT_PERFORMANCE_DAILY — limited to Collections routing profiles and voice calls. Two smaller queries feed the other tabs: call detail (one row per voice call, last 35 days, times converted to Central) and missed dialer calls (a per-day count of abandoned campaign contacts on Collections campaigns/queues).

## Impact

The manual version was a weekly pull that took 1–2 hours updating call metrics and sending them out. Now the pull time is zero and the daily numbers are ready as soon as the page opens — **240 minutes saved a month** (60 minutes per pull × 1 pull per week × 4 weeks).

Decisions it feeds:

- Daily team standup numbers.
- Who is under- or over-producing, and the Active % and first-call times behind that.
- How much time goes to lunch, breaks, and meetings vs. working.
- Dialer vs. manual mix.
- Missed dialer calls, as a staffing signal.
- A historical research tool for performance questions — flagging status misuse or low production during the month instead of after it.

## The dashboard

Agent names and customer numbers are blacked out in these screenshots.

**Daily summary — KPI tiles with prior-period comparison**

![Daily summary](images/Summary_Tab.png)

**Calls per day by type, and active vs. non-active hours**

![Charts](images/Two_Charts.png)

**By agent table**

![By agent](images/Agent_Table.png)

**Status detail**

![Status detail](images/Status_Tab.png)

**Call detail**

![Call detail](images/Call_Tab.png)

## Output — format

Web dashboard (Daily summary, Status detail, Call detail) with Excel extracts. The summary also computes an Active % column per agent.

## Files

- `sql/collections-team-daily-performance-dashboard.sql` — the Snowflake query behind the daily summary. Table names only, no schemas; no real agent or customer data appears anywhere.

## Notes on sharing

Sharing: show code, table names only — no schemas. Screenshots are published with agent names and customer numbers blacked out; the workbook extract is not published.
