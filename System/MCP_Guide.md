# MCP Guide

When working with MCP server configurations, always validate the config is correct and the server is reachable before proceeding with dependent tasks. Known issue: mcp-remote may not be available in all environments.

## Platform MCPs

| MCP | When to use |
|-----|-------------|
| Atlassian | **Fallback only.** Use for Confluence create, update, or CQL search — operations `acli` cannot perform. For everything else, use `acli` first. Temperamental — throw an immediate error and pause the task if it does not connect. |
| Glean | Company context, people lookup, internal search. |
| Todoist | Task and project management. |
| Loom Transcript | Fetch and read Loom video transcripts. |
| Microsoft 365 | Calendar events (`outlook_calendar_search`, `find_meeting_availability`), email search, SharePoint. Use for all calendar operations in planning/review skills. |

## Internal MCPs (in `core/mcp/`)

| Server | Purpose |
|--------|---------|
| `work_server.py` | Goals, weekly priorities, tasks, focus suggestions, pillar alignment |
| `loom_library_server.py` | Loom video library — list recordings, fetch transcripts by URL |

> **Deprecated:** `calendar_server.py` (local AppleScript calendar) is no longer active. All calendar operations use the Microsoft 365 MCP.
