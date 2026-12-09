---
name: ads
description: "Sprinklr Ads MCP scope: PAID and PAID_OWNED_EARNED reporting. Use when answering paid-ads quantitative questions on the ads scope."
---

Read-only Sprinklr **Ads** reporting. Engines: `PAID` (ad delivery hierarchy) and `PAID_OWNED_EARNED` (combined paid / owned / earned and boosted-post views).

Not in scope here: social-only analytics without paid (`/social`), paid-only without P/O/E (`/paid`), marketing planning (`/marketing`), advocacy, CFM, or listening.

## Tools

1. **ads_search_reports** — start here: find the report that answers the question, in PAID and PAID_OWNED_EARNED.
2. **ads_search_fields** — field candidates; pass `report_ref` from `ads_search_reports`, which searches that report's fields at once. Without `report_ref` it searches the whole engine through a backend call that often takes over a minute: use that only when no report fits.
3. **ads_lookup_values** — resolve dimension labels to backend IDs.
4. **ads_fetch_widget_data** — complete `widget_request` with matching `engine`.
5. **ads_get_entity_info** — enrich known paid (or P/O/E) value IDs.
6. **ads_search_dashboards** / **ads_read_dashboard** / **ads_search_widgets** — a saved dashboard the question names, or the one on screen: its filters, and each widget as a complete `ads_fetch_widget_data` `widget_request`. `ads_read_dashboard` and `ads_search_widgets` take the dashboard's id from a `ads_search_dashboards` row or the screen. Run a widget by passing its `widget_request` with `time.start` / `time.end` set to the question's dates. Load the `dashboard-reporting` skill for the saved-dashboard workflow.

## When to use which engine

- **PAID** — ordinary advertising performance and ad-hierarchy entities (initiative, ad set, ad).
- **PAID_OWNED_EARNED** — organic vs paid splits, boosted posts, or combined P/O/E metrics that PAID alone cannot answer.

The word “total” alone does not select PAID_OWNED_EARNED. Keep metric definitions from the two engines distinct; do not treat them as interchangeable with Social PLATFORM.

General performance reports and segmented/channel-specific reports differ: use a channel-specific report for age, gender, placement, or device breakdowns when a general report lacks those fields. Establish the entity’s channel (lookup parent context or `ads_get_entity_info`) before channel-dependent breakdowns.

When searching cost metrics, try **Spent** as well as Spend.

For grouped-row ids, names, and date fields, `list_mcp_skills` / `load_mcp_skill` (`widget-row-identities`).

## References

- `references/settings.json`
