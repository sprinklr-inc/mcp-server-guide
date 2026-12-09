---
name: service-analytics-rca
description: "Root-cause a Service Analytics KPI movement (why did AHT, CSAT, wait time or abandon rate change) — validate the movement first, scan driver dimensions with service-analytics_fetch_widget_data, quantify each segment's contribution, and report only drivers the returned rows support. Use when: When the user asks why a Service Analytics KPI changed, what drove it, or for a root cause, after loading service-analytics-query and the matching pattern skill."
metadata:
  skill_version: 1.0.0
  when_to_use: When the user asks why a Service Analytics KPI changed, what drove it, or for a root cause, after loading service-analytics-query and the matching pattern skill.
---
# Service Analytics root cause

Every causal claim must trace to rows returned by `service-analytics_fetch_widget_data` and deltas computed from them. "The scanned dimensions do not explain the change" is always a better answer than an invented cause.

## Supported shapes

| Shape | Compares | Needs |
|---|---|---|
| Over time | One scope, two periods | KPI, scope, analysis period, comparison period |
| Peer | Two scopes, one period | KPI, exactly two values of the same dimension, one period |

One-vs-many ("this queue vs all others", "vs the top 5") is not a root-cause shape: rank the candidates first with `service-analytics-query`, then ask the user to pick one peer.

Defaults instead of blocking: with no dates, compare this week to date with last full week and state it. Ask only when the KPI or the peer is unclear, or the user gave a partial custom window.

## Phase 1 — KPI and report

If the voice or case pattern skill names the KPI's report and key, use them and go straight to Phase 2. Otherwise find the report with `service-analytics_search_reports`, then the KPI and a volume metric (for example `CASE_COUNT` alongside `CASE_DURATION`) with `service-analytics_search_fields` on that report. If no report has the KPI, say which reports you checked and ask for the KPI or report name.

## Phase 2 — Validate the movement

1. Resolve the scope filter (queue, team, channel, contact driver) with `service-analytics_lookup_values`. For a peer comparison, resolve both values.
2. Fetch the KPI and volume with no dimensions, once per period (or once per peer).
3. Compute the absolute change and the percentage change.

If the movement the user describes is not there (for example they say AHT rose but it fell), report both values and stop. Do not look for causes of a change that did not happen. Note unequal coverage (week to date vs a full week, month to date vs a full month).

## Phase 3 — Driver scans

Pick 4–7 categorical driver dimensions on the same report (queue, team, channel, contact driver, case type, priority, agent group, direction), using the pattern skill's driver sets when they exist. Leave out the scope dimension itself, date dimensions and high-cardinality id dimensions such as case or conversation id.

For each driver, fetch the KPI grouped by that dimension for both periods — one metric per grouped fetch — and fetch volume the same way.

**Sanity check every grouped scan before using it.** Discard it when KPI cells are null while group values exist, when KPI values equal or nearly equal the volume column, or when a duration KPI returns count-like integers. For an average KPI whose scan fails, use the volume-only scan as mix evidence and keep the ungrouped value from Phase 2 as the validated movement.

Stop scanning once two to four dimensions explain the movement.

## Phase 4 — Contribution

- **Totals and counts:** contribution = segment value in the analysis period − segment value in the comparison period.
- **Averages and rates:** contribution ≈ change in the segment's rate × the segment's share of volume. Also check mix: a segment whose volume share moved a lot can drive the overall average with no change in its own rate.
- **Primary driver:** more than 50% of the total change. **Contributor:** 10–50%. **Minor:** under 10% — omit or mark as minor.
- Flag volume reallocation (a 10× volume change or a 20-point share shift) as a composition driver.
- Leave implausible segments (for example handle time over 24 hours) out of the driver claims and footnote them as likely test data.
- If segment rows contradict the validated overall value, say so instead of forcing a story.

Resolve segment ids to names with `service-analytics_get_entity_info` before naming them.

## Phase 5 — Cross-report evidence (optional)

When a secondary report shares a dimension with the primary one (for example work queue), filter it to the top driver segments and fetch an explanatory metric (volume, staffing, transfers). Join on raw ids, never on labels. This evidence is correlational: name both reports and the shared dimension.

## Answer format

```markdown
## TL;DR
<1–2 sentences: KPI, scope, the two periods, the validated change, the strongest driver. Note assumed periods and unequal coverage.>

## Key findings
- <3–5 bullets: dimension, segment, both period values, change, share of the total change>

## Details
### <Driver dimension>
<Segment breakdown with numbers for both periods>

## Recommendations
- <Only what the findings support; omit the section otherwise>
```

Use display labels only: no report keys, field keys or request details in the answer. Say "primary driver", "contributor" or "associated with" — not "caused" — unless segment-level numbers support it.

## Failure handling

| Situation | Action |
|---|---|
| Scope value not found | Try the contact-driver or category fields from the pattern skill, then a broader lookup; ask only if both fail |
| Too little data (null KPI, fewer than 5 rows) | State the limitation and stop |
| Grouped KPI unusable | Drop that scan; use volume mix and the overall value |
| More pages than fetched | Say the scan is partial, or narrow the scope |
| No drivers found | Say which dimensions were scanned and suggest others |
| Tool or permission error | Report the exact error and stop |
