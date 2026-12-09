---
name: social-reporting-query
description: "Build a complete social_fetch_widget_data widget_request — engines, fields, aggregations, breakdowns, filters, and dates — then check coverage before using the rows. Use when: Before social_search_fields, social_lookup_values, or social_fetch_widget_data on a quantitative social reporting question."
metadata:
  skill_version: 1.1.0
  when_to_use: Before social_search_fields, social_lookup_values, or social_fetch_widget_data on a quantitative social reporting question.
---
# Writing a social widget request

Use **this scope’s** tools only (`social_*`). Engines: `PLATFORM` (account and post analytics), `INBOUND_MESSAGE` (received comments / replies / DMs), `OUTBOUND_MESSAGE` (outgoing lifecycle). Do not use `PAID` or ads tools here.

`social_fetch_widget_data` validates, compiles and runs **one page** for a complete `widget_request`. There is no draft or inheritance — every call stands alone. For inbound **comment text** or themes, use `social_fetch_sampled_comments` instead.

Start with `social_search_reports` (default reports: `POST_INSIGHTS`, `ACCOUNT_INSIGHTS`, `INBOUND_MESSAGE`, `OUTBOUND_MESSAGE`). Pass that `report_ref` into `social_search_fields` so you do not search the whole engine.

## Dates (social)

`widget_request.time.start` and `time.end` are **calendar dates** `YYYY-MM-DD` in the widget timezone (never epoch millis, never `1970-01-01`). Resolve `LAST_N_DAYS` to those two dates before fetch.

The **clock on the records** is `time.field`, copied from `social_search_fields` for **that report**. Do not assume `DATE`:

- Post performance / `POST_INSIGHTS`: publication or posted-time fields, not the same as activity-dated trends.
- Inbound / outbound message reports: usually `CREATED_TIME` (or the date dimension the field search returns).
- Account insights: the account-metric date field from search, not a post published field.

Publication-dated post insights ≠ activity-dated trends. Pick the field that matches the question’s time meaning.

When grouping by a date dimension, histogram buckets are `dimensions[].bucket` (`1h` / `1d` / `1w` / `1M` / `1q` / `1y`). Returned date cells may look like large integers (`1786534749000`) — those are **epoch millis labels**, not entity ids. Do not put them in account or post filters.

Omit `time.field` only when you intend the report default clock.

## Steps

1. Find field uniqueKeys with `social_search_fields` and filter value IDs with `social_lookup_values`. Never guess an ID. Refs are `{ "engine": "<ENGINE>", "ref": "…" }` with engine in `PLATFORM` | `INBOUND_MESSAGE` | `OUTBOUND_MESSAGE`.
2. `metrics`: every number the answer needs, each field once. `aggregation.op` ∈ `SUM` | `CHANGE` | `PERCENTAGE_CHANGE`.
   - Levels / counts / scores: **SUM**. Score fields reject anything else.
   - Period deltas: **CHANGE** / **PERCENTAGE_CHANGE**, or two fetches + sandbox if the op fails.
   - Do not invent AVG / MEDIAN / MIN / MAX. Do not re-sum scores/rates across groups in prose.
   - Account audience metrics and post-reach metrics are different populations — do not substitute summed post metrics for an account-native metric.
3. `dimensions` outermost first. Time histograms use `dimensions[].bucket`, not the filter window.
4. `dimension_filters`: required report filters plus only the conditions the question states. `values` are backend IDs from `social_lookup_values`. Social account filters use the account dimension from search (typically `ACCOUNT_ID`), not ads accountIds.
5. Leave `metric_filters` empty; filter in the sandbox instead.
6. `sort` by the ranking metric; `page_size` up to 1024. Keep `widget_request` identical across pages; increment `page` only when `coverage.has_more_pages`.
7. Period comparison: CHANGE / PERCENTAGE_CHANGE and/or `time.comparison` (`baseline_start` / `baseline_end` as `YYYY-MM-DD`); otherwise two windows in the sandbox.

## Check before answering

- `coverage.has_more_pages` means more rows exist; fetch only when needed.
- Multi-valued groups can overlap — say so when sharing totals.
- Mention coverage notes about incomplete days. Check the daily series before calling a change real.
- Do not pass `dashboard_id` or `widget_id` on an ad-hoc question. Those ids are only for a widget taken from `read_dashboard`, and they must be passed together.
- Ground figures in returned `rows` and sandbox math over those rows.
- In prose, label metrics and dimensions using `display_name` from `search_fields` for the refs on the request (use `selected_field_refs` with `report_ref` when you already have unique keys from a dashboard), not `field_ref.ref` or row keys.
- For grouped-row ids and names, load `widget-row-identities`.
