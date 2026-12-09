---
name: dashboard-reporting
description: "Read-only saved-dashboard workflows for this MCP scope: find dashboards, read carried widget query shapes, fetch tabular widget data, and interpret empty or partial results. Use when the user names a dashboard, asks what a dashboard contains, or wants numbers from its widgets. Use when: Before search_dashboards, read_dashboard, search_widgets, or fetch_widget_data for a named or saved dashboard."
metadata:
  skill_version: 1.0.0
  when_to_use: Before search_dashboards, read_dashboard, search_widgets, or fetch_widget_data for a named or saved dashboard.
  scopes: social, ads
---
# Dashboard reporting (read-only)

Operate with **this scope's** dashboard and reporting tools only. Widget data you can fetch is limited to what this scope's reports/engines and the caller's permissions allow.

Clients see `{scope}_` prefixed names. On Social that is `social_*`; on Ads that is `ads_*`. Call the prefixed names, never the plain ones.

Never create, edit, delete, clone, lock, move, share, or export dashboards.
Never invent owners, share rosters, chart types, layout, or tag inventories.

## Tools (when present on this scope)

| Goal | Tool | Rules |
|------|------|--------|
| Find dashboards | `{scope}_search_dashboards` | `query` = name/tag words; `""` may return a first page. Keep `dashboard_id` and `name` from the **same** row. |
| Read structure | `{scope}_read_dashboard` | `dashboard_id` (name optional). Optional title `query`, IANA `timezone`. `include_requests` defaults true; pass `false` for a tab/title catalog only. |
| Widgets by id | `{scope}_search_widgets` | Id only; often limited to recently changed dashboards. Prefer `{scope}_read_dashboard` when unsure. Same `include_requests` flag. |
| Run widget data | `{scope}_fetch_widget_data` | Pass the full `widget_request`. Always set `time.start` and `time.end` (`YYYY-MM-DD`). |
| Field / value help | `{scope}_search_reports`, `{scope}_search_fields`, `{scope}_lookup_values` | Rebuild or extend queries when widgets are incomplete. Only within this scope's engines. |

## Workflow

1. `{scope}_search_dashboards({ query })` → pick one row; keep id and name together.
2. Orient (optional on large dashboards): `{scope}_read_dashboard({ dashboard_id, include_requests: false })` → tabs and widget titles.
3. `{scope}_read_dashboard({ dashboard_id, timezone, query?, include_requests: true })` for the widgets to run (default already includes requests).
3b. **Resolve field labels** before summary or fetch: for each widget you will describe or run, call `{scope}_search_fields` with `report_ref` = that widget's `widget_request.report_constraint`, `queries` = any non-empty phrase (the unique keys are fine), and `selected_field_refs` = every `field_ref.ref` on metrics, dimensions, `dimension_filters`, `time.field`, plus dashboard-level `dimension_filters` field refs. Merge `native` and `custom` hits into a map ref → `display_name`. User-facing text uses `display_name`; keep unique keys only inside tool arguments.
4. Per widget:
   - Has `widget_request` → may run (still check `not_carried`).
   - Only `not_carried` / no request → not executable via this MCP; say so.
5. Copy `widget_request` unchanged (filters already merged). When `time` has only `timezone`, copy `start`/`end` from `saved_window` on the same payload or set explicit `time.start` / `time.end` for the question. Relative presets still need resolved dates before fetch. Keep `engine` / report / metrics / dimensions unless intentionally rebuilding.
6. `{scope}_fetch_widget_data({ widget_request, page, page_size, dashboard_id, widget_id })`. Accessible account/client scope is applied here, not on read. Pass the same `dashboard_id` and that row's `widget_id`. Do this for `{scope}_search_fields`, `{scope}_lookup_values`, and `{scope}_get_entity_info` on that widget too. The server loads the saved widget and allows another selected scope only when the request engine and report match it. Omit both ids for a query that is not that saved widget.
7. Answer with **rows first**, then coverage and dropped fields. Label metrics, dimensions, and filters with resolved `display_name`, not raw unique keys.

## What is carried

- Top-level `dimension_filters` are **dashboard-level only** (informational). Do **not** merge them into `widget_request` — each widget's `widget_request.dimension_filters` are already merged like the UI (dashboard + tab when the tab has filters enabled + compare subsection + widget); widget-level filters win for the same field.
- Pass each `widget_request` **as-is** into `{scope}_fetch_widget_data` (with `dashboard_id` / `widget_id` when it is that saved widget). **Account/workspace accessible filters are not on the carry** — fetch adds or intersects them at query time.
- Each widget may include `widget_id`, `title`, optional `description`, `tab`, `not_carried`, and `widget_request` when `include_requests` is true.
- A widget is runnable only when this scope returns a complete `widget_request` whose `engine` / report is supported here.
- When the dashboard defines tabs, every returned widget includes `tab`; widgets not placed on a tab are omitted.
- Other engines or unsupported shapes often appear only in `filters_not_carried` / `not_carried` (listed, not fetchable).
- Sorts, exotic filters, and some metrics/group-bys may be dropped into `not_carried`.
- Dashboard `dimension_filters` may be empty even when opaque filters are listed — those are not reconstructible from the payload alone.
- `widget_request.time` uses locked **tab** time when that tab has filters enabled; else widget time with dashboard locked window / sibling fallbacks. Set `time.start` and `time.end` (`YYYY-MM-DD`) before fetch when missing; never `1970-01-01`.
- `saved_window` and per-widget `widget_request.time` include `start`/`end` when the dashboard locked window or any widget saved epoch dates; otherwise only `timezone` is carried.
- Keep `engine` and `report_constraint` from the carried request; never invent an engine from a channel name. If `not_carried` lists the metric the user asked for, do not fetch — rebuild with `{scope}_search_fields` on that report.
- Not returned: chart type, layout positions, owner, folder, share recipients, full tag list.

## Governance (interpret empty data)

**Sharing a dashboard does not grant underlying data access.**

| Layer | If missing |
|-------|------------|
| Dashboard share (View/Edit) | Dashboard may not appear or may fail to read |
| Module / reporting role | Tool or server capability gap |
| Source ACL (accounts, surveys, topics, connectors, …) | Readable dashboard, empty or erroring widgets |
| This scope's engine scope | Widget references an engine this MCP does not serve |

External share links (password, expiry, Hide PII) are out of scope for these tools.

## Failure dictionary

| Symptom | Action |
|---------|--------|
| Id/name pair rejected | Re-`{scope}_search_dashboards`; use the exact returned pair |
| `{scope}_search_widgets` recency / not found | Use `{scope}_read_dashboard` with id + name |
| `widgets: []` + foreign `filters_not_carried` | Report titles/engines; do not invent queries outside this scope |
| Widget only `not_carried` | Say unreproducible; rebuild only if the user asks and fields exist here |
| Empty fetch rows | Adjust date window; consider source ACL |
| Backend 5xx / GraphQL errors | Retry once; then report outage |
| Search `has_more` with no page API | Narrow `query` |

## Response rules

- Lead with the user's answer (structure or numbers).
- Distinguish dashboard metadata vs carried widgets vs fetched rows.
- Stay inside this scope's tools and data; do not route around ACL with other systems.
