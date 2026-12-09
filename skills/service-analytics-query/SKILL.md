---
name: service-analytics-query
description: "Answer a Service Analytics question — numbers (what, how many, trend, top or bottom, compare) with service-analytics_fetch_widget_data, picking report and field keys, filters, aggregation, time and timezone; definitions and how-to with service-analytics_search_knowledge_base, answering only from the knowledge base. Use when: Before the first service-analytics_search_fields, service-analytics_lookup_values, service-analytics_fetch_widget_data or service-analytics_search_knowledge_base call for a Service Analytics question."
metadata:
  skill_version: 1.0.0
  when_to_use: Before the first service-analytics_search_fields, service-analytics_lookup_values, service-analytics_fetch_widget_data or service-analytics_search_knowledge_base call for a Service Analytics question.
---
# Answering a Service Analytics question

`service-analytics_fetch_widget_data` validates, compiles and runs **one page** of one complete `widget_request`. There is no draft or inheritance: every call stands alone. The gateway shows tools as `service-analytics_{name}`; call the prefixed names.

## Route the question first

| The user asks for… | Do this |
|---|---|
| A number, list, ranking, trend or comparison | This skill, plus one domain pattern skill |
| Voice agents, voice queues, telephony AHT, wait, abandon, service level, transfers, occupancy | Load `service-analytics-voice-patterns` |
| Cases, CSAT score, case handle time, case count, contact drivers, topics, channel, AI evaluation score | Load `service-analytics-case-patterns` (not the voice skill) |
| Why a KPI moved, root cause, drivers | Also load `service-analytics-rca` |
| A definition or how-to ("what does AHT mean", "how do I build a dashboard") | `service-analytics_search_knowledge_base` — see **Definitions and how-to questions** below |
| Create or change a widget or dashboard | Not supported — this scope is read-only. Offer the same numbers as a table |
| Summarize a dashboard, tab or widget | Not supported on this scope. Offer to fetch the KPIs the user cares about instead |

"What is AHT?" asks for a definition; "What was AHT last week?" asks for a number.

## Definitions and how-to questions

- Call `service-analytics_search_knowledge_base` with `question` = the user's question as asked, plus `language` when it is not English. The engine comes from the scope.
- Answer only from the returned `answer` text. For each entry in `citations` that has a `link`, end with `Read more: <title> — <link>`.
- An empty `answer` means the search returned nothing: no relevant article, or no knowledge base set up in this environment. Say the knowledge base returned no answer for the question and suggest Sprinklr Help; do not claim the topic is undocumented, and do not fill the gap from general knowledge.
- A question that asks for both ("what is AHT, and what was it last week?"): answer the definition from the knowledge base, then fetch the number.

## Steps

1. **Report.** If a pattern skill names the report, use it. Otherwise call `service-analytics_search_reports` with the user's keywords and keep the chosen row's `report_ref`. Always send the report explicitly in the request; an omitted report silently falls back to the scope default.

2. **Fields.** When the request already has unique keys (for example from `read_dashboard`), call `service-analytics_search_fields` with the same `report_ref` and those keys as `selected_field_refs` so `display_name` is available for summaries. If a pattern skill names the key, send it verbatim. Otherwise call `service-analytics_search_fields` with `queries` = the user's words, `report_ref` = the chosen report, and `kind` = `metric` or `dimension`. Results come back in two pages, `native` and `custom`: check both before saying a field does not exist. An exact (case-insensitive) `display_name` match wins; if two fields match equally, ask the user and name the candidates by label.
3. **Filters.** For every value the user names (queue, agent, channel, contact driver), call `service-analytics_lookup_values` with that dimension's `field_ref`, the `report_ref` and `query` = the user's label, and use the returned `value_id`. Never guess an id. Apply every value the user named: "Live Chat, Email and Voice" is one `IN` filter with three ids.
   - Ambiguous matches ("chat" matches several channels): drop deprecated values and values unrelated to the user's word; if more than one remains, run one grouped fetch on that dimension for the period and keep those with data; ask only if more than one still has data, showing labels, never ids.
   - Do not add a channel filter on a voice-only report just because the user said "voice".
4. **Request.** Do not pass `dashboard_id` or `widget_id` unless this query is a saved widget from `read_dashboard`; then pass both and keep that widget's engine and report. Build one `widget_request` and call `service-analytics_fetch_widget_data` with `page` 0 and a `page_size` large enough for the answer (up to 1024).

```json
{
  "engine": "SERVICE_ANALYTICS",
  "report_ref": {"engine": "SERVICE_ANALYTICS", "ref": "VOICE_QUEUE_REPORT"},
  "metrics": [
    {"field_ref": {"engine": "SERVICE_ANALYTICS", "ref": "AVG_AE_PER_ASSIGNMENT_WAIT_TIME"}, "aggregation": {"op": "SUM"}}
  ],
  "dimensions": [
    {"field_ref": {"engine": "SERVICE_ANALYTICS", "ref": "WORK_QUEUE"}}
  ],
  "dimension_filters": [
    {"field_ref": {"engine": "SERVICE_ANALYTICS", "ref": "<dimension key>"}, "operator": "IN", "values": ["<value_id>"]}
  ],
  "sort": [
    {"field_ref": {"engine": "SERVICE_ANALYTICS", "ref": "AVG_AE_PER_ASSIGNMENT_WAIT_TIME"}, "direction": "DESC"}
  ],
  "time": {"start": "<YYYY-MM-DD>", "end": "<YYYY-MM-DD>"},
  "timezone": "<IANA timezone>"
}
```

   - `dimensions` are nested outermost first. A `sort` entry must use the same `ref` as one of the metrics or dimensions.
   - Ordering is not guaranteed by the backend: sort the returned rows yourself before ranking.

## Field keys

- A pattern-skill key (for example `CASE_DURATION`, `REQUIRED_USER`, `date`) is the backend field name. Send it exactly, including its case.
- A `field_ref` from `service-analytics_search_fields` is sent unchanged.
- Never derive a key from another: do not add or strip `D_` / `M_<report>_` prefixes and do not change case.

## Aggregation

Every metric needs `aggregation.op`: `SUM`, `AVG`, `COUNT`, `MIN`, `MAX` or `COUNT_DISTINCT`.

- A metric whose label contains Average, Avg, %, Percentage, Rate, Ratio, Occupancy or Utilization is already computed by the engine. Use `SUM`; `AVG` returns an average of averages. The word "average" in the user's question usually names such a metric rather than the aggregation.
- Counts and volumes: `SUM` on the report's count metric (for example `CASE_COUNT`), never `COUNT` on a dimension.
- When a pattern skill names an aggregation for a metric, follow it, also where it differs from the label rule above: the rule goes by the display label, not the key (`AVG_AI_SCORE` is labelled AI Evaluation Score and takes `AVG`).

## Time and timezone

- `time.start` and `time.end` are inclusive whole days (`YYYY-MM-DD`) in `timezone`. This server cannot query part of a day; if the user names clock hours, say the answer covers whole days.
- Timezone: the one the user names; otherwise one already used in the conversation; otherwise `UTC`, and say so.
- No time named: this month (1st through today). Comparisons and vague "why" questions: this week to date vs last full week. "Last 1 year": the 365 days ending today. State the assumed period. Use the real current date; a wrong year returns valid-looking empty data.
- Period comparison: two fetches with identical requests except `time`. Note unequal coverage (week-to-date vs a full week, month-to-date vs a full month).
- Daily trend: add the report's date dimension (`date` on voice, digital-agent and agent-status reports) to `dimensions`; rows come back in daily buckets. Do not pick rows by position: days with no data are left out.

## Reading results

- `rows` hold one entry per group (or one row with no dimensions). Grouped values usually come back as display labels; when a value is a raw id, call `service-analytics_get_entity_info` with the same `report_ref` as the fetch (at most 50 ids per call) before naming it.
- A label of `Unshared Work Queue` means that queue is not shared with the user. Show it with that label and say so; do not try to find its real name another way.
- `coverage.has_more_pages: true` means more rows exist. Fetch the next page with the same `widget_request` and `page_size` only when the answer needs them. Never take a bottom-N from the tail of a descending page while more pages exist; sort ascending instead.
- If grouped rows return with null metrics, split the request: one metric per grouped fetch.
- Rank on one entity dimension only (for example `WORK_QUEUE`, not also `WORK_QUEUE_UID`, which duplicates rows). Exclude zero-volume entities before a bottom-N; if every entity is zero, say there is not enough data.
- An empty result is valid. Before concluding there is no data, run one fetch with the filters removed to separate "no data" from "wrong filter".

## Presenting the answer

- Lead with the answer. Use display labels, never backend keys or report names in prose.
- Percentages to one decimal place; durations human-readable (duration metrics are in seconds: 154 → 2m 34s); counts with thousands separators; remove any `§§` currency placeholder.
- Flag implausible values (for example an average handle time over 24 hours) as a likely data or test artifact rather than an operational result.
- State the period, timezone, report and filters used, and say when results are partial.

## Errors

| Error | Action |
|---|---|
| `Engine … is not enabled for scope` | Send `SERVICE_ANALYTICS` as the engine |
| `Field … is not available to query in this report` | The key does not exist on that report, or its query name differs from its catalog id. Use a pattern-skill key if one covers the field; otherwise tell the user that field cannot be queried through this server yet. Do not transform the key and retry |
| Permission or authorization error | Report it exactly. Every Service Analytics tool, including `service-analytics_search_knowledge_base`, needs the Service Analytics permission on Reporting Dashboards in Sprinklr |
| `This request includes agent-level data that is restricted by an active Agent Masking policy.` | Tell the user exactly that: the partner's Agent Masking policy blocks agent-level data for these filters and dates. Do not widen the dates, drop or change filters, or switch reports to get the numbers |
| Timeout or server error | Retry once with a smaller `page_size` and one metric; then report the error |

Never fill a gap with invented data, metrics or conclusions.
