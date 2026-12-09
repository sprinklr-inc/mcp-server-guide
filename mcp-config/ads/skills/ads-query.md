---
name: ads-query
description: "Build a complete fetch_widget_data widget_request that answers a paid-ads quantitative question — right fields, aggregations, breakdowns, filters and sorting — and check coverage before using the rows. Use when: Before calling ads_search_fields, ads_lookup_values, or ads_fetch_widget_data to answer a quantitative ads reporting question."
metadata:
  skill_version: 1.0.0
  when_to_use: Before calling ads_search_fields, ads_lookup_values, or ads_fetch_widget_data to answer a quantitative ads reporting question.
---
# Writing a widget request

Sprinklr reporting stores records in reports; each report has dimensions and measurements.
`ads_fetch_widget_data` validates, compiles and runs **one page** for a complete `widget_request`.
There is no draft, inheritance, or list-replacement — every call stands alone.

The gateway exposes these as `{scope}_{plainName}` (here `ads_…`). The server still registers the plain names `search_fields`, `lookup_values`, and `fetch_widget_data`. Prefer engine `PAID` unless the question needs organic vs paid / boosted (`PAID_OWNED_EARNED`).

## Steps
1. Find field uniqueKeys with `ads_search_fields` and filter value IDs with `ads_lookup_values`. Never guess
   an ID; a near miss is refused or ambiguous. Refs are always `{ "engine": "<ENGINE>", "ref": "…" }`.
2. Put in `metrics` every number the answer needs, each field once. Every metric needs
   `aggregation.op` ∈ `SUM` | `CHANGE` | `PERCENTAGE_CHANGE`
   (written as `aggregation: { "op": "…" }`).
   - Levels / counts / score pass-through: **SUM**. Score fields reject anything else.
   - Period deltas: **CHANGE** / **PERCENTAGE_CHANGE**, unless the product skill says they fail
     there; then two fetches + sandbox.
   - Do not invent AVG / MEDIAN / MIN / MAX — those ops are not in the contract; use sandbox math
     on returned rows when needed. Scores/rates are already computed per group — do not re-sum them
     across groups in prose.
3. `dimensions` outermost first, as deep as the question needs. Time **histogram** bucketing is
   `dimensions[].bucket` (`1h` / `1d` / `1w` / `1M` / `1q` / `1y`), not the filter window.
4. `dimension_filters`: the report's required filter plus every condition the question states —
   and only those. Each is
   `{"field_ref": {"engine": ..., "ref": ...}, "operator": "IN" | "NIN", "values": [...]}`;
   `values` are backend IDs from `ads_lookup_values` (or enum tokens the backend accepts).
5. Leave `metric_filters` empty — not supported yet; filter client-side in the sandbox instead.
6. `sort` by the metric the question ranks on; set `page_size` large enough for the groups you need
   (up to 1024). Keep `widget_request` and `page_size` identical across pages; increment `page`
   only when `coverage.has_more_pages` and you still need more rows.
7. Period comparison: use CHANGE / PERCENTAGE_CHANGE and/or an explicit `time.comparison`
   (`baseline_start` / `baseline_end` as ISO dates) where the product skill allows them; otherwise
   fetch both windows with the same request and compute the change in the sandbox.
8. `time`: reporting period only — `start` / `end` as ISO `YYYY-MM-DD`, plus Context `timezone`.
   Omit `time_field_ref` to use the report default clock.

## Check before answering
- `coverage.has_more_pages` means more rows exist; fetch only when the answer needs them.
- Groups of a multi-valued field can overlap — say so when sharing totals.
- Mention any coverage note about incomplete days or gaps in the answer.
- In prose use `display_name` from `search_fields` (`selected_field_refs` + `report_ref` when keys are already known), not raw refs.
- Omit `dashboard_id` and `widget_id` unless the request is a saved dashboard widget; then pass both and keep the saved engine and report.
- Ground figures in returned `rows` (human-readable column labels) and sandbox math over those rows.
- Search cost metrics as **Spent** as well as Spend.
