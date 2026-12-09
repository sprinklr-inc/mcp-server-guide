---
name: ads-reporting-query
description: "Build a complete ads_fetch_widget_data widget_request — PAID vs P/O/E, fields, aggregations, breakdowns, filters, and dates — then check coverage before using the rows. Use when: Before ads_search_fields, ads_lookup_values, or ads_fetch_widget_data on a quantitative paid-ads reporting question."
metadata:
  skill_version: 1.1.0
  when_to_use: Before ads_search_fields, ads_lookup_values, or ads_fetch_widget_data on a quantitative paid-ads reporting question.
---
# Writing an ads widget request

Use **this scope’s** tools only (`ads_*`). Engines: `PAID` (ad delivery hierarchy) and `PAID_OWNED_EARNED` (paid / owned / earned and boosted posts). Do not use Social `PLATFORM` here.

`ads_fetch_widget_data` validates, compiles and runs **one page** for a complete `widget_request`. There is no draft or inheritance — every call stands alone.

Prefer engine `PAID` unless the question needs organic vs paid / boosted (`PAID_OWNED_EARNED`). Start with `ads_search_reports` (defaults: `DAILY_AD_STAT`, `PAID_OWNED_EARNED_STAT`). Pass that `report_ref` into `ads_search_fields`.

## Dates (ads)

`widget_request.time.start` and `time.end` are **calendar dates** `YYYY-MM-DD` in the widget timezone (never epoch millis, never `1970-01-01`). Resolve `LAST_N_DAYS` to those two dates before fetch.

Paid daily stats almost always clock on **`DATE`**. Copy `time.field` from `ads_search_fields` for that report; do not use Social `CREATED_TIME` or post published-time fields.

Histogram bucketing is `dimensions[].bucket` (`1h` / `1d` / `1w` / `1M` / `1q` / `1y`), not the filter window. Date cells in rows are day labels for that `DATE` field — not Social epoch-millis buckets unless `search_fields` said the dimension is a timestamp.

Channel-specific reports (age, gender, placement, device) use the same `YYYY-MM-DD` window; pick the channel-specific report when the general report lacks those dimensions.

## Steps

1. Find field uniqueKeys with `ads_search_fields` and filter value IDs with `ads_lookup_values`. Never guess an ID. Refs are `{ "engine": "PAID" | "PAID_OWNED_EARNED", "ref": "…" }`.
2. `metrics`: every number the answer needs, each field once. `aggregation.op` ∈ `SUM` | `CHANGE` | `PERCENTAGE_CHANGE`.
   - Levels / counts / scores: **SUM**.
   - Period deltas: **CHANGE** / **PERCENTAGE_CHANGE**, or two fetches + sandbox if the op fails.
   - Do not invent AVG / MEDIAN / MIN / MAX. Do not re-sum scores/rates across groups.
   - Search cost metrics as **Spent** as well as Spend.
   - Keep PAID and PAID_OWNED_EARNED metric definitions distinct.
3. `dimensions` outermost first (initiative → ad set → ad when the question is hierarchical).
4. `dimension_filters`: required report filters plus only the conditions the question states. `values` are backend IDs from `ads_lookup_values`. Establish the entity’s channel (`ads_get_entity_info` or parent context) before channel-dependent breakdowns.
5. Leave `metric_filters` empty; filter in the sandbox instead.
6. `sort` by the ranking metric; `page_size` up to 1024. Keep `widget_request` identical across pages; increment `page` only when `coverage.has_more_pages`.
7. Period comparison: CHANGE / PERCENTAGE_CHANGE and/or `time.comparison` (`baseline_start` / `baseline_end` as `YYYY-MM-DD`); otherwise two windows in the sandbox.

## Check before answering

- `coverage.has_more_pages` means more rows exist; fetch only when needed.
- Multi-valued groups can overlap — say so when sharing totals.
- Mention coverage notes about incomplete days.
- Do not pass `dashboard_id` or `widget_id` on an ad-hoc question. Those ids are only for a widget taken from `read_dashboard`, and they must be passed together.
- Ground figures in returned `rows` and sandbox math over those rows.
- In prose, label metrics and dimensions using `display_name` from `search_fields` for the refs on the request (use `selected_field_refs` with `report_ref` when you already have unique keys from a dashboard), not `field_ref.ref` or row keys.
- For grouped-row ids and names, load `widget-row-identities`.
