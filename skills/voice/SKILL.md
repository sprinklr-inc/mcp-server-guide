---
name: voice
description: "Sprinklr Voice MCP scope: outbound campaigns, segments, and voice reporting. Use when answering voice campaign or dialer questions."
---

Read-only Voice campaign configuration, segment monitoring and historical reporting.
Keep the caller's tenant, workspace and accessibility filters.

Load `campaign-queries` for campaign search, processing/execution state, redial
strategy and UI monitoring counts. Use the exact advertised campaign tool names.

For historical call metrics, connectivity, campaign rankings and lead inventory,
load `voice-campaign-reporting` for the request contract. These tools belong to the
Voice scope; their server names are plain names and the gateway adds `voice_`:

1. **voice_search_reports** — discover reports in SERVICE_ANALYTICS / VOICE.
2. **voice_search_fields** — discover dimensions and standard/custom metrics;
   use returned field refs and read both native and custom pages.
3. **voice_lookup_values** — resolve dimension labels to backend IDs.
4. **voice_fetch_widget_data** — execute a complete `widgetRequest` with explicit
   dates, timezone and every user-requested filter.
5. **voice_get_entity_info** — resolve known IDs in batches of at most 50.

CCASS_VOICE_ANALYTICS and VOICE_INVENTORY_REPORT_V2 use SERVICE_ANALYTICS;
the VOICE report uses VOICE. Never treat these engines as interchangeable.
Preserve the date window and filters on follow-up questions. Check errors and
coverage before interpreting rows; missing values are unavailable, not zero.

## References

- `references/settings.json`
