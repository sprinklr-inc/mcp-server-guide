# <img src="Sprinklr Icon.png" alt="" width="32" height="32"> Sprinklr MCP Server Guide

Connect Claude to Sprinklr over the remote MCP server at `https://mcp.sprinklr.com/mcp`. Sign-in uses Sprinklr OAuth (browser). After login you pick environment and product scope (Social, Ads, Listening, Voice, Service Analytics, Context). Tools are scoped to that choice.

This repo is one **portable Agent Plugin** ([OpenAI plugin package](https://developers.openai.com/plugins/build/plugins)): `plugin.json`, `mcp.json`, and `skills/`. ChatGPT, Codex, and Claude Code all consume it. You do **not** need a second repo. Cursor / VS Code can still add `https://mcp.sprinklr.com/mcp` manually.

## ChatGPT / Codex (OpenAI)

One GitHub repo is enough for ChatGPT, Codex, and Claude. Do not add a second repo or a parallel plugin folder.

Root `plugin.json` (`extensions.com.openai`) plus `mcp.json` is the portable Agent Plugin. `.codex-plugin/plugin.json` is the Codex compatibility overlay (same skills and `mcp.json`; no `.app.json` until ChatGPT issues a real `asdk_app_…` id). `.claude-plugin/` is Claude only.

`mcp.json` is Streamable HTTP + OAuth **authorization code + PKCE (S256)**. Resource identifier is `https://mcp.sprinklr.com/mcp` (matches gateway protected-resource metadata). Sprinklr does **not** support DCR or CIMD. ChatGPT must use a **pre-registered** confidential client (`client.mode: provided`, `client_secret_post`). Put the client id in `mcp.json` when that app exists; enter the secret in the ChatGPT dashboard, never in the zip.

**ChatGPT**

1. Plugins → **+** → **Add custom MCP server** (or install this folder / zip as a custom plugin).
2. Server URL: `https://mcp.sprinklr.com/mcp`.
3. Complete OAuth, then pick environment and scope on the Sprinklr picker.

**Codex**

```bash
codex plugin marketplace add sprinklr-inc/mcp-server-guide
```

Or load a zip of this repo (plugin files at the zip root, including `plugin.json` and `mcp.json`).

## Claude Code

Add this GitHub repo as a marketplace, then install the plugin:

```bash
claude plugin marketplace add sprinklr-inc/mcp-server-guide
claude plugin install sprinklr@sprinklr
```

In a session:

```
/plugin marketplace add sprinklr-inc/mcp-server-guide
/plugin install sprinklr@sprinklr
```

Claude loads `.mcp.json` (`https://mcp.sprinklr.com/mcp`). On first tool use, complete OAuth in the browser, then pick env + scope.

### Manual MCP only (no plugin)

```bash
claude mcp add --transport http sprinklr https://mcp.sprinklr.com/mcp
```

Useful commands:

```bash
claude mcp list
claude mcp get sprinklr
claude mcp remove sprinklr
```

## Claude Desktop / Claude.ai

1. Add a custom connector with URL `https://mcp.sprinklr.com/mcp` (Streamable HTTP).
2. Allow the OAuth redirect when prompted (`https://claude.ai/api/mcp/auth_callback` is already allowlisted on the gateway).
3. Finish env + scope on the Sprinklr picker, then confirm tools appear.

Equivalent config:

```json
{
  "mcpServers": {
    "sprinklr": {
      "type": "http",
      "url": "https://mcp.sprinklr.com/mcp"
    }
  }
}
```

## What you get

| Scope | Typical tools |
| --- | --- |
| **social** | `search_reports`, `search_fields`, `lookup_values`, `fetch_widget_data`, `get_entity_info`, `fetch_sampled_comments`, dashboards |
| **ads** | reporting + dashboards (PAID engines) |
| **listening** | `search_listening_entity`, `research_query_metrics`, reporting lookup |
| **voice** | campaign/segment tools + reporting |
| **service-analytics** | reporting + `search_knowledge_base` |
| **context** | `me_get_current_user` |

Gateway names are `{scope}_{tool}` (for example `social_fetch_widget_data`). Use the skills in `skills/` for how to call them.

## Skills in this plugin

Skills follow the [Agent Skills](https://agentskills.io/specification) layout: `skills/<name>/SKILL.md` with YAML `name` + `description`, and `name` equal to the folder. Optional `references/` holds scope `settings.json` / `prompts.json`. Bodies are the platform packs from `mcp-config/` (also kept verbatim in this repo).

`reporting-query` exists in both Social and Ads, so those skills are `social-reporting-query` and `ads-reporting-query` (folder and `name` must be unique).

| Skill | Role |
| --- | --- |
| `connect-sprinklr` | OAuth / env / scope |
| `social`, `ads`, `voice`, `service-analytics` | Scope instructions |
| `social-reporting-query`, `ads-reporting-query`, `ads-query` | Widget-request playbooks |
| `dashboard-reporting`, `domain-social`, `widget-row-identities` | Social (and ads where noted) |
| `campaign-queries`, `voice-campaign-reporting` | Voice |
| `service-analytics-*` | Service Analytics |

## Other clients

### Cursor

```json
{
  "mcpServers": {
    "sprinklr": {
      "url": "https://mcp.sprinklr.com/mcp"
    }
  }
}
```

### VS Code

Add an HTTP MCP server with URL `https://mcp.sprinklr.com/mcp` and id `sprinklr`.

## Prompting

- Stay in the **scope you authorized**. Social reporting is not Ads; Listening is not Social posts.
- Discover reports and field refs with tools. Do not invent field unique keys or entity IDs.
- For inbound **comment text**, use `fetch_sampled_comments`. For **counts**, use `fetch_widget_data`.

## Repo layout

```
plugin.json                       # portable Agent Plugin + extensions.com.openai
mcp.json                          # streamable-http + OAuth (OpenAI)
.codex-plugin/plugin.json         # Codex compatibility overlay
.mcp.json                         # Claude / Codex MCP connector + oauth_resource
.claude-plugin/                   # Claude Code marketplace + plugin.json
assets/                           # OpenAI logo / composerIcon
Sprinklr Icon.png                 # README / Claude listing
skills/<name>/SKILL.md            # Agent Skills
mcp-config/                       # verbatim platform packs
```

## License

Internal Sprinklr connector docs. Do not publish customer data from MCP tool results.
