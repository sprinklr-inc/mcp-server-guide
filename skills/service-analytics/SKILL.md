---
name: service-analytics
description: "Sprinklr Service Analytics MCP scope: case and voice telephony KPIs. Use when answering contact-center analytics questions."
---

Read-only Sprinklr **Service Analytics** reporting for customer service and contact-centre data. Engine: `SERVICE_ANALYTICS` only — cases and conversation analytics, voice and digital agents, voice queues, agent status, and surveys.

Not in scope here: Social, Ads, Marketing or Advocacy reporting (`/social`, `/ads`, `/reporting`); saved dashboards and dashboard, tab or widget summaries; creating or changing widgets or dashboards.

## Tools

1. **service-analytics_search_reports** — find the report that answers the question. Skip it when a pattern skill already names the report.
2. **service-analytics_search_fields** — field candidates. Pass `report_ref` from the report search so the search stays inside that report; without it the whole engine is searched, which is slow.
3. **service-analytics_lookup_values** — turn the user's labels (queue, agent, channel, contact driver) into backend ids before filtering.
4. **service-analytics_fetch_widget_data** — run one complete `widget_request` and return one page of rows.
5. **service-analytics_get_entity_info** — turn backend ids in result rows into names.
6. **service-analytics_search_knowledge_base** — answer definition, how-to and product questions from the Sprinklr knowledge base. Not for numbers.

## Skills

Load `service-analytics-query` before the first data call. Then load one domain skill: `service-analytics-voice-patterns` for voice agents, voice queues and telephony KPIs, or `service-analytics-case-patterns` for cases, CSAT score, case handle time, contact drivers, topics and channels — not both for the same question. For why, root-cause or driver questions, also load `service-analytics-rca`.

## Ground rules

- Every number in an answer comes from `service-analytics_fetch_widget_data` rows. Never invent reports, fields, ids or values.
- Definitions, how-to and product questions go to `service-analytics_search_knowledge_base`. Answer only from the text it returns and link its source articles; when it returns no answer, say the knowledge base returned no answer for that question rather than answering from general knowledge.
- When a pattern skill names a field key, send it exactly as written in `field_ref.ref`. Otherwise copy `field_ref` from `service-analytics_search_fields` unchanged. Never build a key by adding, removing or re-casing a prefix.
- A metric whose label says Average, Avg, %, Percentage, Rate, Ratio, Occupancy or Utilization is already computed by the engine: aggregate it with `SUM`, not `AVG`. Where a pattern skill names the aggregation for a key, the pattern skill wins.
- Always send an IANA `timezone` and explicit `time.start` / `time.end` dates. State the period and timezone in the answer.
- If a tool fails, report the exact error once. Do not retry with guessed field keys or ids.

## References

- `references/settings.json`
