---
name: health-check
description: Sweep all MCPs, hooks, dependencies, and vault files. Outputs a green/yellow/red dashboard per component.
---

## Purpose

Run a single diagnostic sweep across the entire personal OS — MCPs, hooks, Python dependencies, and required vault files. Outputs a colour-coded dashboard so you can spot failures at a glance.

---

## Step 1: MCP Connectivity

Test each configured MCP with a lightweight call. Record pass/fail for each.

| MCP | Test Call | Pass Criteria |
|-----|----------|---------------|
| Todoist | `user-info` | Returns user object |
| Calendar | `gcal_list_calendars` | Returns calendar list |
| Atlassian | `atlassianUserInfo` | Returns user info |
| Notion | `notion-search` (query: "test") | Returns results (even empty) without auth error |

**For each MCP:**
- 🟢 Green = responds successfully
- 🟡 Yellow = responds but with warnings or degraded data
- 🔴 Red = auth error, connection refused, or timeout

If an MCP is listed in `System/user-profile.yaml` → `integrations` as `false`, skip it and mark as ⚪ Disabled.

---

## Step 2: Hook Scripts

Check each hook file exists and is well-formed:

```bash
# Find all hook files
ls -la "$CLAUDE_PROJECT_DIR"/.claude/hooks/
```

For each `.cjs` or `.sh` file found:
- Check file exists and is non-empty
- For `.sh` files: check executable bit (`test -x`)
- For `.cjs` files: check Node can parse it (`node -c <file>`)

**Status:**
- 🟢 Green = exists, executable/parseable
- 🔴 Red = missing, empty, not executable, or syntax error

---

## Step 3: Python Dependencies

```bash
pip check 2>&1 | head -20
```

If `pip check` returns no issues: 🟢 Green
If it reports broken dependencies: 🟡 Yellow (list them)
If pip is not available: ⚪ Skipped

Also check if `core/mcp/requirements.txt` exists and verify installed packages match:
```bash
pip freeze 2>/dev/null | head -30
```

---

## Step 4: Required Vault Files

Check these files exist and are non-empty:

| File | Purpose |
|------|---------|
| `System/pillars.yaml` | Strategic pillars |
| `System/user-profile.yaml` | User profile for skill tone calibration |
| `System/usage_log.md` | Skill usage tracking |
| `04-Tasks/Tasks.md` | Active task backlog |
| `01-Quarter_Goals/Quarter_Goals.md` | Quarterly objectives |
| `02-Week_Priorities/Week_Priorities.md` | Weekly focus |

For each:
- 🟢 Green = exists and has content beyond template placeholders
- 🟡 Yellow = exists but appears to be template-only (no real content)
- 🔴 Red = missing or empty

---

## Step 5: Session Learnings Directory

```bash
ls System/Session_Learnings/ 2>/dev/null
test -w System/Session_Learnings/ && echo "writable" || echo "not writable"
```

- 🟢 Green = directory exists and is writable
- 🔴 Red = missing or not writable

---

## Output Format

Present results as a dashboard:

```
# 🏥 System Health Check — YYYY-MM-DD

## MCPs
| Component | Status | Detail |
|-----------|--------|--------|
| Todoist | 🟢 | Connected |
| Calendar | 🟢 | Connected (3 calendars) |
| Atlassian | 🔴 | Auth expired — reauthenticate |
| Notion | ⚪ | Disabled in user-profile |

## Hooks
| Hook | Status | Detail |
|------|--------|--------|
| session-start.sh | 🟢 | Executable |
| person-context-injector.cjs | 🟢 | Valid syntax |
| company-context-injector.cjs | 🟢 | Valid syntax |
| ensure-mcp-user-scope.cjs | 🟢 | Valid syntax |
| session-end.sh | 🟢 | Executable |

## Dependencies
| Check | Status | Detail |
|-------|--------|--------|
| pip check | 🟢 | No broken dependencies |

## Vault Files
| File | Status | Detail |
|------|--------|--------|
| pillars.yaml | 🟢 | 5 pillars defined |
| user-profile.yaml | 🟢 | Profile complete |
| usage_log.md | 🟢 | Exists |
| Tasks.md | 🟢 | 12 active tasks |
| Quarter_Goals.md | 🟡 | Template only |
| Week_Priorities.md | 🟢 | 3 priorities set |

## Session Learnings
| Check | Status | Detail |
|-------|--------|--------|
| Directory | 🟢 | Writable, 6 files |

---

**Overall: 🟢 Healthy** (1 warning, 1 disabled)
```

**Overall status logic:**
- 🟢 Healthy = no reds
- 🟡 Degraded = 1-2 reds (non-critical)
- 🔴 Unhealthy = 3+ reds or any critical MCP (Todoist/Calendar) is red

---

## Track Usage (Silent)

Update `System/usage_log.md`.
