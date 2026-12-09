---
name: social
description: "Sprinklr Social MCP scope: PLATFORM, INBOUND_MESSAGE, OUTBOUND_MESSAGE reporting. Use when answering organic social, comment, or inbound/outbound questions on the social scope."
---

Read-only Sprinklr **Social** reporting. Engines: `PLATFORM` (account and post analytics), `INBOUND_MESSAGE` (received comments / replies / DMs), `OUTBOUND_MESSAGE` (outgoing lifecycle).

Not in scope here: paid ad hierarchy (`/paid`, `/ads`), cross Social+Ads (`/social_ads`), marketing campaign planning or tasks (`/marketing`), advocacy, CFM, or listening.

## Tools

1. **social_search_reports** — start here: find the report that answers the question, in the three social engines.
2. **social_search_fields** — field candidates; pass `report_ref` from `social_search_reports`, which searches that report's fields at once. Without `report_ref` it searches the whole engine through a backend call that often takes over a minute: use that only when no report fits.
3. **social_lookup_values** — resolve dimension labels to backend IDs.
4. **social_fetch_widget_data** — complete `widget_request` with matching `engine`.
5. **social_get_entity_info** — enrich known IDs (post, account, …); use `social_lookup_values` first for names.
6. **social_fetch_sampled_comments** — backend-sampled **INBOUND_MESSAGE** comment text for an explicit filter + receipt-time scope. Use for summarizing what people wrote; not for exact counts (use `social_fetch_widget_data` for totals/rankings). Filters need inbound dimension refs (resolve with `social_lookup_values`). For post scope, use the inbound Post ID dimension — not `POST_ID_NO_LOOKUP`. Sampled rows are not representative; an empty sample does not prove zero comments. Load `domain-social` for post-to-comment workflows.
7. **social_search_dashboards** / **social_read_dashboard** / **social_search_widgets** — a saved dashboard the question names, or the one on screen: its filters, and each widget as a complete `social_fetch_widget_data` `widget_request`. `social_read_dashboard` and `social_search_widgets` take the dashboard's id from a `social_search_dashboards` row or the screen. Run a widget by passing its `widget_request` with `time.start` / `time.end` set to the question's dates. Load the `dashboard-reporting` skill for the saved-dashboard workflow.

## Engine guide

- **PLATFORM** — account metrics (followers, page views) vs post metrics (engagement, reach). Publication-dated post insights ≠ activity-dated trends; pick by the question’s time meaning. PLATFORM can include promoted activity on owned channels; organic-only needs explicitly organic metrics (or use `/ads` / `/social_ads` for PAID_OWNED_EARNED).
- **INBOUND_MESSAGE** — received message volume and filters; not post performance.
- **OUTBOUND_MESSAGE** — draft / scheduled / failed / published outgoing content.

Account audience demographics and audience reached by posts are different populations. Do not substitute summed post metrics for an account-native metric.

For grouped-row ids, names, and date fields, `list_mcp_skills` / `load_mcp_skill` (`widget-row-identities`).

## Post identity fields (PLATFORM)

- Prefer **Outbound Post** (`POST_ID`) for readable post names/captions in breakdowns — despite the key name, this is the display/name dimension.
- Prefer **Post Id** (`POST_ID_NO_LOOKUP`) for numeric Sprinklr post IDs used in filters, reuse, or follow-up queries — despite the key name, this is the actual post ID.
- Do not default to **Post Name** when searching for post identity fields.
- Display labels from a result row are not entity IDs; use `social_lookup_values` / `social_get_entity_info` with the ID dimension when transferring identities.

## References

- `references/settings.json`
- `references/prompts.json`
