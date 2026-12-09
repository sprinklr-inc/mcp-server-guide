---
name: service-analytics-case-patterns
description: "Report and field keys for case and conversation-analytics questions — CSAT score, case handle time, case count, contact drivers, topics, channel, AI evaluation score — plus known wrong choices to avoid and a bounded drilldown after a case KPI answer. Use when: Before service-analytics_fetch_widget_data for a question about cases, case CSAT score, case handle time, contact drivers, topics or channels. Not for voice telephony KPIs."
metadata:
  skill_version: 1.0.0
  when_to_use: Before service-analytics_fetch_widget_data for a question about cases, case CSAT score, case handle time, contact drivers, topics or channels. Not for voice telephony KPIs.
---
# Case query patterns

Use these keys directly as `field_ref.ref` with engine `SERVICE_ANALYTICS`; skip report and field search when a pattern below covers the question. Read `service-analytics-query` for request shape, time and result rules. For voice telephony KPIs use `service-analytics-voice-patterns` instead.

Keep the same report and channel field across follow-up questions about the same KPI.

## Field map

**`CASE_SUMMARY_REPORT`** — case KPIs

| User term | Key | Kind | Aggregation |
|---|---|---|---|
| CSAT (predicted CSAT score) | `CASE_PREDICTED_CSAT_SCORE` | metric | `AVG` |
| AHT / case handle time | `CASE_DURATION` | metric | `AVG` |
| Case count / volume | `CASE_COUNT` | metric | `SUM` |
| AI evaluation score | `AVG_AI_SCORE` | metric | `AVG` |
| Contact driver / intent | `CONV_INTENT_ID` | dimension (ids; resolve labels before naming) | — |
| Day of week | `DAY_OF_WEEK` | dimension | — |

**`CASE_LEVEL_ANALYTICS`** — case breakdowns

| User term | Key | Kind |
|---|---|---|
| Channel | `SN_TYPE` | dimension |
| Topic name | `CONV_TOPIC_NAME` | dimension |
| Topic type | `CONV_TOPIC_TYPE` | dimension |
| Agent | `REQUIRED_USER` | dimension |

For a count or CSAT metric on `CASE_LEVEL_ANALYTICS`, find the key with `service-analytics_search_fields` on that report; do not reuse a `CASE_SUMMARY_REPORT` key without confirming it exists there.

## Routing

- CSAT, case AHT, case count or AI score as a KPI (overall, trend, compare, top/bottom), or by contact driver → `CASE_SUMMARY_REPORT`.
- By channel, topic name or topic type → `CASE_LEVEL_ANALYTICS`.
- A KPI broken down by channel or topic: get the channels or topics from `CASE_LEVEL_ANALYTICS`, then query the KPI on `CASE_SUMMARY_REPORT` with a filter on a common dimension, only if one exists on both reports. If none exists, say so and offer the closest single-report breakdown. Never guess a join key.

## Common questions

- **Case count by contact driver:** `CASE_SUMMARY_REPORT`, dimension `CONV_INTENT_ID`, `CASE_COUNT` `SUM`.
- **AHT by contact driver:** `CASE_SUMMARY_REPORT`, dimension `CONV_INTENT_ID`, `CASE_DURATION` `AVG`.
- **CSAT this week vs last week:** `CASE_SUMMARY_REPORT`, `CASE_PREDICTED_CSAT_SCORE` `AVG`, no dimensions, two fetches.
- **CSAT by contact driver / top drivers by CSAT:** `CASE_SUMMARY_REPORT`, dimension `CONV_INTENT_ID`, `CASE_PREDICTED_CSAT_SCORE` `AVG`; sort the rows yourself.
- **AI evaluation score by driver:** `CASE_SUMMARY_REPORT`, dimension `CONV_INTENT_ID`, `AVG_AI_SCORE` `AVG`.
- **CSAT or AHT trend by day:** this server does not yet bucket `CASE_SUMMARY_REPORT` by day. For a short window (up to about 14 days) run one fetch per day with `time.start` = `time.end` = that day; for longer windows, give the period value and say a daily trend is not available here.
- **Weekday vs weekend volume:** `CASE_SUMMARY_REPORT`, dimension `DAY_OF_WEEK`, `CASE_COUNT` `SUM`, with the user's `timezone`. Sum Monday–Friday and Saturday–Sunday from the returned rows.
- **Channel-wise case volume:** `CASE_LEVEL_ANALYTICS`, dimension `SN_TYPE`, plus the report's case-count metric from field search.
- **Top topics / topic type distribution:** `CASE_LEVEL_ANALYTICS`, dimension `CONV_TOPIC_NAME` or `CONV_TOPIC_TYPE`, plus the report's volume metric from field search.
- **Agent CSAT, voice vs chat:** this skill owns the question. Use one `CASE_LEVEL_ANALYTICS` fetch with dimensions `REQUIRED_USER` and `SN_TYPE`, a predicted-CSAT metric confirmed on that report, and an `SN_TYPE` filter with the voice and chat ids from `service-analytics_lookup_values`. Do not mix the voice agent report's CSAT delta with a case CSAT score; only when the user asks for the CSAT delta itself, use `service-analytics-voice-patterns`.
- **Least productive agents, digital and voice:** rank separately — digital on `DIGITAL_AGENT_PERFORMANCE_REPORT` (`HANDLED_INTERACTIONS` `SUM`, by `REQUIRED_USER`), voice on `VOICE_AGENT_PERFORMANCE_V2` (`TOTAL_VOICE_CALLS_CONNECTED_COUNT` `SUM`, by `REQUIRED_USER`). Exclude zero-volume agents before taking the bottom N.
- **Lowest evaluation score by topic:** find the quality-evaluation metric with field search — it is not `AVG_AI_SCORE`. Combine it with topics only through a common dimension present on both reports; otherwise say the join is not supported.

## Case AHT caveat

When `CASE_DURATION` is grouped and the rows come back null, or the durations equal the case counts, the grouped values are unusable. Keep the overall (ungrouped) `CASE_DURATION` `AVG` as the KPI and use `CASE_COUNT` `SUM` by the same dimension only as volume-mix evidence.

## After a case KPI answer: bounded drilldown

When the KPI implies diagnosis (a spike, drop, issue, or CSAT / AHT / evaluation outcome), add a short drilldown after the answer:

1. Answer the KPI; if a change is implied, confirm it with a comparison period first.
2. Run 1–3 drilldowns, keeping the top 3–5 segments each: contact driver (`CONV_INTENT_ID`) first, then topic or channel.
3. Rank segments by impact (KPI value together with volume), not by value alone.
4. Turn each finding into a concrete next step (routing, coaching, knowledge content, automation).

Transcripts and case summaries are not available through this scope. Say "numeric evidence only; transcript-level proof is not available here" instead of inventing examples.

## Known wrong choices

| Question | Wrong | Right |
|---|---|---|
| CSAT (case analytics) | Voice `PER_AGENT_CSAT_DELTA` or a survey question field | `CASE_PREDICTED_CSAT_SCORE` on `CASE_SUMMARY_REPORT` |
| Case AHT | Total duration (`SUM`), or a voice AHT report | `CASE_DURATION` `AVG` on `CASE_SUMMARY_REPORT` |
| Case count | `COUNT` on a dimension | `CASE_COUNT` `SUM` |
| Contact driver | A topic field | `CONV_INTENT_ID` on `CASE_SUMMARY_REPORT` |
| Channel | An unconfirmed case-report field | `SN_TYPE` on `CASE_LEVEL_ANALYTICS` |
| Topic | Contact driver as a proxy | `CONV_TOPIC_NAME` / `CONV_TOPIC_TYPE` on `CASE_LEVEL_ANALYTICS` |
| Agent CSAT, voice vs chat | Voice delta for voice, case score for chat | One `CASE_LEVEL_ANALYTICS` fetch with `REQUIRED_USER` + `SN_TYPE` |
| Least productive, digital + voice | `CASE_SUMMARY_REPORT` for digital; a bottom N of zero-volume agents | Separate digital and voice agent reports; exclude zero volume |
| "Last 1 year" | The previous calendar year | The 365 days ending today |
