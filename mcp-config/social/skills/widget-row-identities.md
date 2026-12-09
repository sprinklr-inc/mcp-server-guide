---
name: widget-row-identities
description: "How to copy ids from grouped fetch rows into filters, and when to enrich names. Use when: When grouping, filtering, or naming accounts or posts from fetch_widget_data."
metadata:
  skill_version: 1.0.0
  when_to_use: When grouping, filtering, or naming accounts or posts from fetch_widget_data.
  scopes: social, ads
---
# Widget row identities

Load this before `fetch_widget_data`, `lookup_values`, or `get_entity_info` on this server.

## Filters

Grouped cells are `{label, value_id, parent_context}`.

- Copy **`value_id`** into `dimension_filters.values`.
- Do not copy `label`, a channel handle, or a 24-hex Mongo id.
- If `value_id` is missing, `lookup_values` with the display name, then filter on the returned `value_id`.
- `lookup_values` matches names, not numeric ids. For an id you already have, call `get_entity_info`.

## Names and channel

Fetch rows often have **no display name and no `parent_context`**. `label` may be the same numeric id as `value_id`. That is still the filter id.

For a caption, account name, or channel, pass that `value_id` to `get_entity_info`. Do not treat a missing name as a missing id.

## Dates

- Pick the date dimension from **`search_fields` on that report**. `DATE` is not on every report (`POST_INSIGHTS` uses published/trend fields).
- Date buckets that look like large integers (`1786534749000`) are epoch millis, not entity ids. Do not put them in account/post filters.

## Posts (PLATFORM)

- **Outbound Post** (`POST_ID`) is the caption/name dimension.
- **Post Id** / **Outbound Post Id** (`POST_ID_NO_LOOKUP`) is the numeric id for filters.
- Do not default to a field named Post Name.

## Field titles (metrics and dimensions)

Fetch rows and carried `widget_request` objects use backend unique keys, not human labels. Before summarizing a dashboard or naming columns in prose, call `search_fields` with `report_ref` and `selected_field_refs` set to those keys. Use each item's `display_name` in the answer; reserve unique keys for tool arguments only.

When the row came from a saved dashboard widget, pass that dashboard_id and widget_id into get_entity_info and lookup_values. Omit both for an ad-hoc fetch.
