---
name: connect-sprinklr
description: "Connect ChatGPT, Codex, or Claude to Sprinklr MCP (OAuth, environment, product scope). Use when the user cannot see Sprinklr tools, auth fails, or they ask how to install the Sprinklr plugin."
---

# Connect Sprinklr MCP

Remote server: `https://mcp.sprinklr.com/mcp` (Streamable HTTP + OAuth authorization code + PKCE S256). Protected resource: `https://mcp.sprinklr.com/mcp`. Docs: `https://developer.sprinklr.com/guides/sprinklr-mcp`. Support: `tickets@sprinklr.com`. Sprinklr does not support DCR or CIMD; ChatGPT must use a pre-registered confidential client (`client_secret_post`). Enter the client secret in the ChatGPT dashboard, never in this plugin.

## ChatGPT

1. Plugins → **+** → **Add custom MCP server**, or install this plugin zip (`plugin.json` + `mcp.json` at the zip root).
2. Server URL: `https://mcp.sprinklr.com/mcp`.
3. Complete OAuth in the browser, then pick **environment** and **product scope** on the Sprinklr picker.

## Codex

```bash
codex plugin marketplace add sprinklr-inc/mcp-server-guide
```

Or load a zip of this repo. Then complete OAuth the same way.

## Claude Code

```bash
claude plugin marketplace add sprinklr-inc/mcp-server-guide
claude plugin install sprinklr@sprinklr
```

Or MCP only:

```bash
claude mcp add --transport http sprinklr https://mcp.sprinklr.com/mcp
```

## First tool call

1. The client starts OAuth. User signs in to Sprinklr in the browser.
2. User picks **environment** and **product scope** on the Sprinklr picker.
3. Tools appear as `{scope}_{name}` (example: `social_search_reports`).

If tools are missing: reconnect, confirm OAuth finished, and confirm the scope matches the question (Social vs Ads vs Listening vs Voice vs Service Analytics).

## Scope routing

| User intent | Scope to authorize |
| --- | --- |
| Owned social posts, comments, inbound/outbound | `social` |
| Paid / ads hierarchy | `ads` |
| Listening topics, mention research | `listening` |
| Voice campaigns / dialer | `voice` |
| Contact-center analytics | `service-analytics` |
| Who am I | `context` |

Do not call tools from a scope that was not selected. Ask the user to reconnect with the right scope instead of guessing another product's engines.
