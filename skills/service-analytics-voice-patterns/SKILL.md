---
name: service-analytics-voice-patterns
description: "Report and field keys for voice questions — agent AHT, talk, hold and ACW time, connected and offered calls, transfers, queue wait time, abandons, service level, occupancy, login and status — plus voice-vs-chat comparisons and known wrong choices to avoid. Use when: Before service-analytics_fetch_widget_data for a question about voice agents, voice queues or telephony KPIs. Not for case CSAT score or contact-driver questions."
metadata:
  skill_version: 1.0.0
  when_to_use: Before service-analytics_fetch_widget_data for a question about voice agents, voice queues or telephony KPIs. Not for case CSAT score or contact-driver questions.
---
# Voice query patterns

Use these keys directly as `field_ref.ref` with engine `SERVICE_ANALYTICS`. Where only a display name is given, find the key with `service-analytics_search_fields` on that report (`report_ref`), matching the display name exactly. Read `service-analytics-query` for request shape, time and result rules.

Voice reports are already voice-only: do not add a channel filter.

## Which report

| Question is about… | Report |
|---|---|
| An individual agent on calls (AHT, talk, hold, ACW, calls handled, transfers, dead air, mute) | `VOICE_AGENT_PERFORMANCE_V2` |
| A queue (queue AHT, wait time, abandons, service level, transfer rate, queue volume) | `VOICE_QUEUE_REPORT` |
| Agent occupancy or utilization | `AGENT_OCCUPANCY` |
| Login, logout, status time, adherence | `AGENT_STATUS_REPORT_V2` |
| Digital (chat, email, messaging) agent performance | `DIGITAL_AGENT_PERFORMANCE_REPORT` |

## Keys

**`VOICE_AGENT_PERFORMANCE_V2`**

| User term | Key or display name | Aggregation |
|---|---|---|
| Agent | `REQUIRED_USER` (dimension) | — |
| Day (trend) | `date` (dimension) | — |
| Direction (inbound / outbound) | `C_DIRECTION` (dimension) | — |
| AHT | `AVERAGE_HANDLE_TIME_AGENT` | `SUM` (engine-computed average) |
| Calls handled / answered | `TOTAL_VOICE_CALLS_CONNECTED_COUNT` (Number of Connected Calls) | `SUM` |
| Calls offered / presented | `VOICE_CALLS_OFFERED_COUNT_FOR_AGENT` (Number of Offered Calls) | `SUM` |
| Agent CSAT delta | `PER_AGENT_CSAT_DELTA` | `AVG` |
| Talk, hold, ACW time | Handle Time (Agent), Talk Time (Agent), Hold Time (Agent), ACW Time (Agent); ACW Time (post call), ACW Time (during call); Average Talk / Hold / ACW Time; Pending ACW Count | `AVG` for the per-call time metrics; `SUM` for counts and for metrics labelled "Average …" |
| Transfers | Blind / Warm Transfers Initiated and Received, Transfers Initiated (Blind/Warm) | `SUM` |
| Dead air, mute, hold count | Dead Air Time (Agent), Mute Time (Agent), Mute Count (Agent), Hold Count (Agent) | `SUM` |

**`VOICE_QUEUE_REPORT`** (per assignment)

| User term | Key or display name | Aggregation |
|---|---|---|
| Queue | `WORK_QUEUE` (dimension; never also `WORK_QUEUE_UID`) | — |
| Direction | `C_DIRECTION` (dimension) | — |
| Queue AHT | `AVERAGE_HANDLE_TIME_PER_ASSIGNMENT_VOICE` | `SUM` (engine-computed; never `AVG`) |
| Calls (volume) | `TOTAL_CALLS_PER_ASSIGNMENT` | `SUM` |
| Wait time | `AVG_AE_PER_ASSIGNMENT_WAIT_TIME` (Average Wait Time (Per Assignment)) | `SUM` |
| Abandons | Number of Calls Abandoned in Queue (Per Assignment), % Total Abandoned Calls (Per Assignment), Total Calls Short Abandoned (Per Assignment) | `SUM` |
| Service level | Service Level (Per Assignment), Total Calls Answered Within SLA (Per Assignment), Average Time to Answer (Per Assignment) | `SUM` |
| Transfer rate | Transfer Rate (Per Assignment), Work Queue Assignment Count | `SUM` |

**`DIGITAL_AGENT_PERFORMANCE_REPORT`**

| User term | Key | Aggregation |
|---|---|---|
| Agent | `REQUIRED_USER` (dimension) | — |
| Channel | `CHANNEL_INITIAL` (dimension) | — |
| Day (trend) | `date` (dimension) | — |
| Contacts handled | `HANDLED_INTERACTIONS` | `SUM` |
| Handle time (assigned duration — not call AHT) | `HANDLE_TIME` | `AVG` |
| First response time | `FIRST_AGENT_RESPONSE_TIME` | `AVG` |
| Agent CSAT delta | `PER_AGENT_CSAT_DELTA` | `AVG` |

**`AGENT_OCCUPANCY`**: Occupancy %, Utilization %, Logged In Time, Ready Time, Not Ready Time — find keys with field search; aggregate percentages with `SUM`.

## Common questions

- **Top or bottom N agents by AHT:** `VOICE_AGENT_PERFORMANCE_V2`, dimension `REQUIRED_USER`, `AVERAGE_HANDLE_TIME_AGENT` `SUM`; sort rows descending for highest, ascending for lowest.
- **Agent AHT trend:** same report, dimensions `REQUIRED_USER` then `date`.
- **Queue with the highest wait time / queues ranked by wait:** `VOICE_QUEUE_REPORT`, dimension `WORK_QUEUE` only, `AVG_AE_PER_ASSIGNMENT_WAIT_TIME` `SUM`, sort descending, `page_size` at least the N asked for.
- **AHT across all voice queues, this week vs last week:** `VOICE_QUEUE_REPORT`, `AVERAGE_HANDLE_TIME_PER_ASSIGNMENT_VOICE` `SUM`, no dimensions and no filters, two fetches. Report both values and the change; note a partial current week.
- **Abandon rate by queue:** `VOICE_QUEUE_REPORT`, dimension `WORK_QUEUE`, % Total Abandoned Calls, Number of Calls Abandoned in Queue and `TOTAL_CALLS_PER_ASSIGNMENT`.
- **SLA for voice queues:** `VOICE_QUEUE_REPORT`, Service Level (Per Assignment), Total Calls Answered Within SLA, Average Time to Answer.
- **Occupancy for voice agents:** `AGENT_OCCUPANCY`, dimension agent, Occupancy %, Utilization %, Logged In Time, Ready Time.
- **ACW breakdown / dead air:** `VOICE_AGENT_PERFORMANCE_V2` by `REQUIRED_USER` with the ACW or dead-air metrics above.
- **Agent CSAT, voice vs chat:** a CSAT score question — use the recipe in `service-analytics-case-patterns`, not this skill.
- **Agent CSAT delta, voice vs chat** (only when the user asks for the CSAT delta or change during assignment): two reports — `VOICE_AGENT_PERFORMANCE_V2` (no channel filter) and `DIGITAL_AGENT_PERFORMANCE_REPORT` filtered on `CHANNEL_INITIAL`, both `PER_AGENT_CSAT_DELTA` `AVG`. Resolve the chat channel id with `service-analytics_lookup_values` first and name the channel used. Say this is a CSAT change during assignment, not a CSAT score. Fetch the overall values first, then the agent breakdown. If chat comes back empty, confirm `HANDLED_INTERACTIONS` is 0 on the same filter before saying there is no chat data.
- **AHT, voice vs chat:** voice `AVERAGE_HANDLE_TIME_AGENT` `SUM` with `TOTAL_VOICE_CALLS_CONNECTED_COUNT`; chat `HANDLE_TIME` `AVG` with `HANDLED_INTERACTIONS` on `DIGITAL_AGENT_PERFORMANCE_REPORT` filtered to chat. Explain that chat handle time is assigned duration, not call handle time, before comparing.
- **Least productive agents:** rank digital and voice separately (see the case patterns skill); exclude zero-volume agents; if many agents tie at very low volume, call it a low-activity list rather than a quality ranking.

## Grouped queries

- Use one metric per grouped fetch from the start on agent and queue breakdowns; combining an average and a count in one grouped request often returns null metrics on these reports.
- Leave out the aggregate buckets "All Users", agent id `0` and "SprinklrSystem" from rankings, and flag deleted or `-1` queue buckets separately.

## Known wrong choices

| Question | Wrong | Right |
|---|---|---|
| Calls handled / answered by agent | Number of Offered Calls | Number of Connected Calls |
| Queue wait time | Hold time | Average Wait Time (Per Assignment) on `VOICE_QUEUE_REPORT` |
| Queue abandonment, queue volume, queue SLA | `VOICE_AGENT_PERFORMANCE_V2` | `VOICE_QUEUE_REPORT` |
| Occupancy / utilization | `VOICE_AGENT_PERFORMANCE_V2` | `AGENT_OCCUPANCY` |
| Login / logout records | Any performance report | `AGENT_STATUS_REPORT_V2` |
| CSAT score | Agent CSAT delta alone | Case or survey CSAT score (see the case patterns skill) |
| Digital handled volume | Guessed names such as `INTERACTIONS_HANDLED` | `HANDLED_INTERACTIONS` |
| Voice vs chat AHT or CSAT delta | One report, or unfiltered digital as "chat" | Two reports; resolve the chat channel first |
| Agent CSAT, voice vs chat | CSAT delta from the two agent reports | The CSAT score recipe in the case patterns skill |
| Queue AHT or wait | `AVG` on a per-assignment average | `SUM` |

## Root-cause driver sets

When `service-analytics-rca` needs driver dimensions for a voice KPI, prefer (4–7 at most):

- **AHT:** work queue, direction (`C_DIRECTION`), team, agent group, contact driver, day of week. Do not scan channel on `VOICE_QUEUE_REPORT`.
- **Wait time:** work queue, call volume, service level, agent availability.
- **Abandon rate:** work queue, wait time in queue, call volume, service level.
- **Occupancy:** work queue, team, not-ready reason, logged-in time.
- **Transfer rate:** work queue, contact driver, agent group, hold count.
