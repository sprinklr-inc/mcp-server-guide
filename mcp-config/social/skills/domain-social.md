---
name: domain-social
description: Choose Social account, post, trend, and message sources; interpret time, audience breakdowns, comments, and performance changes.
when_to_use: Social analytics or inbound/outbound message questions on the Social scope, including comment themes and post-to-comment workflows.
skill_version: "1.0.0"
---

# Social domain reporting

Use **this scope's** tools only (`social_*`). Engines: `PLATFORM`, `INBOUND_MESSAGE`, `OUTBOUND_MESSAGE`.

### Connect posts to comments

"Summarize comments on the top two posts" depends on identifying those posts first. Reuse their returned identities, then call **`social_fetch_sampled_comments`** with **INBOUND_MESSAGE** dimension filters (inbound Post ID / account / message type as needed) and an explicit comment-receipt time window. Use `social_lookup_values` to resolve filter IDs. Do not pass PLATFORM `POST_ID_NO_LOOKUP` into inbound filters — use the inbound Post ID dimension.

Keep post selection dates separate from comment receipt dates. Comment **counts** and rankings use `social_fetch_widget_data` on INBOUND_MESSAGE; **themes / what people wrote** use `social_fetch_sampled_comments`. Sampled rows are not representative; an empty sample does not prove zero comments.

Load this skill before `social_fetch_sampled_comments` or when routing between PLATFORM post metrics and INBOUND comment text.