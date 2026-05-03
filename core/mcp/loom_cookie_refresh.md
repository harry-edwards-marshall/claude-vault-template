# Loom Cookie Refresh

The Loom Library MCP uses a browser session cookie to access your Loom account. This cookie expires roughly every 30 days.

## Quick Refresh (one-liner)

```bash
core/mcp/scripts/loom_refresh_cookie.sh
```

## Manual Steps

1. Open [loom.com](https://www.loom.com) in your browser and make sure you're logged in
2. Open DevTools: **Cmd+Opt+I** (Mac) or **F12** (Windows)
3. Go to the **Network** tab
4. Reload the page (Cmd+R)
5. Click any request to `loom.com` in the list
6. In the **Headers** tab, find the **Cookie** request header
7. Copy the entire value (right-click > Copy value)
8. Paste into `~/.loom_cookie`:

```bash
pbpaste > ~/.loom_cookie
```

## Verify

```bash
core/mcp/scripts/loom_refresh_cookie.sh --test-only
```

Or restart Cursor and run `loom_check_auth` via the MCP.

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `No cookie file found` | Run the refresh steps above |
| `GraphQL request failed` | Cookie expired — re-run the refresh |
| `authenticated: false` | Make sure you copied the full Cookie header, not just one value |
| Empty transcript | Video may still be processing; try again in a few minutes |

## Cookie Location

`~/.loom_cookie` — a single plain-text file containing the full cookie string. Do not commit this file to version control.
