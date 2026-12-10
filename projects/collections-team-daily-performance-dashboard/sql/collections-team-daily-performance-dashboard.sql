-- Collections Team Daily Performance Dashboard — daily summary query
-- Amazon Connect data in Snowflake, Collections routing profiles, voice calls.
-- Table names only (no database/schema qualifiers). No real agent or customer data.
--
-- One row per agent per day: call counts by type, talk/ACW time, first-call
-- time (Central), and status-time breakdown with active vs. non-active split.
-- Days are grouped by Eastern date; today is excluded as incomplete.

WITH params AS (
  SELECT CONVERT_TIMEZONE('America/New_York', CURRENT_TIMESTAMP())::DATE AS today_et
),
agents AS (
  SELECT instance_alias, username,
         INITCAP(TRIM(COALESCE(NULLIF(TRIM(full_name), ''), username))) AS agent_name
  FROM DIM_AGENT
),
calls AS (
  SELECT c.instance_alias, a.agent_name, c.contact_date AS call_date,
         CASE WHEN c.is_campaign_contact THEN 'DIALER'
              WHEN c.initiation_method = 'OUTBOUND' THEN 'MANUAL'
              WHEN c.initiation_method = 'INBOUND' THEN 'INBOUND' END AS call_type,
         c.initiation_ts, c.talk_duration_sec, c.acw_duration_sec
  FROM FACT_CONTACT c
  JOIN agents a ON a.instance_alias = c.instance_alias AND a.username = c.username
  WHERE c.channel = 'VOICE' AND c.username IS NOT NULL
    AND c.routing_profile_name ILIKE 'Collections%'
),
call_agg AS (
  SELECT instance_alias, agent_name, call_date,
         COUNT_IF(call_type = 'DIALER') AS dialer_calls,
         COUNT_IF(call_type = 'MANUAL') AS manual_outbound_calls,
         COUNT_IF(call_type = 'INBOUND') AS inbound_calls,
         COUNT(*) AS total_calls,
         COUNT_IF(talk_duration_sec > 0) AS calls_with_talk,
         CONVERT_TIMEZONE('UTC', 'America/Chicago', MIN(initiation_ts)) AS first_call_ts_ct,
         SUM(talk_duration_sec) AS talk_time_sec,
         SUM(acw_duration_sec) AS acw_time_sec
  FROM calls WHERE call_type IS NOT NULL
  GROUP BY 1, 2, 3
),
status_agg AS (
  SELECT p.instance_alias,
         INITCAP(TRIM(COALESCE(NULLIF(TRIM(a.agent_name), ''), p.agent))) AS agent_name,
         p.start_interval AS call_date,
         MIN(p.metrics_src) AS metrics_src,
         SUM(p.online_time) AS online_time_sec,
         SUM(p.agent_on_contact_time) AS on_contact_time_sec,
         SUM(p.agent_idle_time) AS idle_time_sec,
         SUM(p.off_call_work_time) AS off_call_work_time_sec,
         SUM(p.lunch_time) AS lunch_time_sec,
         SUM(p.break_time) AS break_time_sec,
         SUM(p.meeting_time) AS meeting_time_sec,
         SUM(p.training_time) AS training_time_sec,
         SUM(GREATEST(0, p.non_productive_time - COALESCE(p.off_call_work_time,0)
             - COALESCE(p.lunch_time,0) - COALESCE(p.break_time,0)
             - COALESCE(p.meeting_time,0) - COALESCE(p.training_time,0))) AS other_non_active_time_sec
  FROM AGENT_PERFORMANCE_DAILY p
  LEFT JOIN (SELECT DISTINCT instance_alias, username, agent_name FROM agents) a
         ON a.instance_alias = p.instance_alias AND a.username = p.agent
  WHERE p.routing_profile ILIKE 'Collections%'
  GROUP BY 1, 2, 3
)
SELECT COALESCE(c.call_date, s.call_date) AS call_date,
       COALESCE(c.agent_name, s.agent_name) AS agent_name,
       COALESCE(c.dialer_calls, 0) AS dialer_calls,
       COALESCE(c.manual_outbound_calls, 0) AS manual_outbound_calls,
       COALESCE(c.inbound_calls, 0) AS inbound_calls,
       COALESCE(c.total_calls, 0) AS total_calls,
       COALESCE(c.calls_with_talk, 0) AS calls_with_talk,
       TO_CHAR(c.first_call_ts_ct, 'HH24:MI:SS') AS first_call_time_ct,
       COALESCE(c.talk_time_sec, 0) AS talk_time_sec,
       COALESCE(c.acw_time_sec, 0) AS acw_time_sec,
       IFF(s.metrics_src = 'api+lake',
           COALESCE(s.on_contact_time_sec,0) + COALESCE(s.idle_time_sec,0) + COALESCE(s.off_call_work_time_sec,0)
           + COALESCE(s.meeting_time_sec,0) + COALESCE(s.training_time_sec,0), NULL) AS active_time_sec,
       IFF(s.metrics_src = 'api+lake',
           COALESCE(s.lunch_time_sec,0) + COALESCE(s.break_time_sec,0) + COALESCE(s.other_non_active_time_sec,0), NULL) AS non_active_time_sec,
       s.online_time_sec,
       s.on_contact_time_sec, s.idle_time_sec, s.off_call_work_time_sec,
       s.lunch_time_sec, s.break_time_sec, s.meeting_time_sec, s.training_time_sec,
       s.other_non_active_time_sec, s.metrics_src,
       IFF(COALESCE(c.total_calls,0) > 0 AND s.metrics_src = 'api+lake' AND COALESCE(s.on_contact_time_sec,0) = 0,
           'CALLS_BUT_NO_ON_CONTACT_TIME', NULL) AS status_dq_flag
FROM call_agg c
FULL OUTER JOIN status_agg s
  ON s.instance_alias = c.instance_alias AND s.agent_name = c.agent_name AND s.call_date = c.call_date
CROSS JOIN params
WHERE COALESCE(c.call_date, s.call_date) < params.today_et
  AND COALESCE(c.call_date, s.call_date) >= DATEADD(day, -90, params.today_et)
  AND (COALESCE(c.total_calls,0) > 0 OR COALESCE(s.online_time_sec,0) > 0)
ORDER BY call_date DESC, agent_name;
