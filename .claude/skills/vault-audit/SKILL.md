---
name: vault-audit
description: Claude OS audit — validates skill file references, MCP configs, hook files, settings.json, and identifies duplicate tools or broken paths across the .claude/ system. Complements /xray (vault content) and /health-check (MCP connectivity).
---

## Purpose

Audit the `.claude/` system itself — not vault content (that's `/xray`) and not live MCP connectivity (that's `/health-check`). This skill checks the *static configuration*: are all the files skills reference actually there? Are there duplicate tool registrations? Is the JSON valid? Are hook files executable?

Run this when something feels broken, after adding or removing skills, or when a new session context is behaving oddly.

---

## Scope

```
.claude/
├── skills/          → Scan 1: skill file references
├── hooks/           → Scan 2: hook file validity
├── settings.json    → Scan 3: JSON validity + hook wiring
├── mcp/             → Scan 4: MCP config consistency
└── agents/          → Scan 5: agent file references
```

---

## Scan 1: Skill File References

For every `SKILL.md` in `.claude/skills/`:

1. Read the file and extract all file path references — anything that looks like a vault path (e.g. `04-Tasks/Tasks.md`, `System/pillars.yaml`, `06-Areas/...`)
2. For each referenced path, check it exists relative to the vault root

```bash
# List all skill SKILL.md files
find .claude/skills -name "SKILL.md" 2>/dev/null | sort
```

**For each path reference found:**
- Strip any leading `./ `
- `test -e <path>` from vault root
- Flag if missing

**Also check:** Each skill folder that contains additional reference files (e.g. `references/`, `examples/`) — verify those files exist and are non-empty.

**Flag:** Any skill with a broken internal file reference → list skill name + missing path.

**Skip:** External URLs, MCP tool names, bash variables, placeholder examples in code blocks.

---

## Scan 2: Hook Files

Check each hook referenced in `settings.json` actually exists and is executable/parseable:

```bash
# List hook files
ls -la .claude/hooks/ 2>/dev/null
```

For each `.sh` file:
```bash
test -x .claude/hooks/<file>.sh && echo "executable" || echo "NOT executable"
```

For each `.cjs` file:
```bash
node -c .claude/hooks/<file>.cjs 2>&1
```

**Cross-check:** Compare the hook files on disk against hooks wired in `settings.json`. Flag:
- Hook files that exist on disk but are NOT referenced in `settings.json` (orphaned hooks)
- Hooks referenced in `settings.json` that don't exist on disk (broken references)

**Status:**
- 🟢 Exists, executable/valid syntax, wired in settings
- 🟡 Exists and valid, but not wired in settings (orphaned)
- 🔴 Referenced in settings but missing on disk, or syntax error

---

## Scan 3: settings.json Validity

```bash
cat .claude/settings.json | python3 -m json.tool > /dev/null 2>&1 && echo "valid" || echo "INVALID JSON"
cat .claude/settings.local.json | python3 -m json.tool > /dev/null 2>&1 && echo "valid" || echo "INVALID JSON"
```

Also check `settings.json` for:
- Duplicate hook entries (same command appearing twice in the same event)
- Permissions list — flag if `Bash` is present without `ensure-mcp-user-scope.cjs` being wired as a PreToolUse hook

**Flag:** Invalid JSON, duplicate hooks, or missing safety hooks.

---

## Scan 4: MCP Config Consistency

Read the MCP configuration (typically in `.claude/mcp/` or `settings.json`):

```bash
ls .claude/mcp/ 2>/dev/null
cat .claude/settings.json | python3 -c "import sys,json; d=json.load(sys.stdin); print(json.dumps(d.get('mcpServers', {}), indent=2))" 2>/dev/null
```

For each configured MCP:
1. Count the number of tools it exposes (if discoverable from config)
2. Check for **duplicate tool names** across MCPs — if two MCPs expose a tool with the same name, flag it
3. Check any `command` or `script` path referenced in the MCP config actually exists on disk

**Specific checks:**
- Loom tools: confirm there is only ONE Loom-related MCP (previous incident: duplicate Loom MCPs caused token bloat)
- Internal MCPs (`core/mcp/*.py`): verify the Python files exist

```bash
ls core/mcp/*.py 2>/dev/null
```

**Flag:** Duplicate tool names, missing script files, Loom duplication.

---

## Scan 5: Agent File References

```bash
find .claude/agents -name "*.md" 2>/dev/null | sort
```

For each agent file found, check any referenced vault paths exist (same logic as Scan 1).

**Flag:** Broken path references in agent definitions.

---

## Scan 6: Dead Skills

List all skills in `.claude/skills/` and check whether each one is referenced anywhere:
- In `CLAUDE.md` (the skills index)
- In the `skills/README.md` skill list
- As a trigger in any hook file

```bash
grep -roh '/[a-z][a-z0-9_-]*' --include="*.md" --include="*.cjs" --include="*.sh" .claude/ 2>/dev/null | sort -u
```

**Flag:** Skills that exist on disk but appear in neither `CLAUDE.md` nor `skills/README.md` → "Undocumented skill — consider adding to index or removing."

**Note:** Don't flag `_available/` sub-skills — those are intentionally not indexed.

---

## Output Format

```markdown
# 🔧 Vault OS Audit — YYYY-MM-DD

## Summary

| Scan | Issues | Severity |
|------|--------|----------|
| Skill file references | X broken | 🟢/🟡/🔴 |
| Hook files | X issues | 🟢/🟡/🔴 |
| settings.json | valid/invalid | 🟢/🔴 |
| MCP config | X issues | 🟢/🟡/🔴 |
| Agent file references | X broken | 🟢/🔴 |
| Dead skills | X undocumented | 🟢/🟡 |

**Overall: [🟢 Clean / 🟡 Minor issues / 🔴 Needs fixing]**

---

## 📄 Skill File References

| Skill | Missing Path |
|-------|-------------|
| `daily-plan` | `System/focus_blocks.md` |

---

## 🪝 Hook Files

| Hook | Status | Detail |
|------|--------|--------|
| `session-start.sh` | 🟢 | Executable, wired |
| `old-hook.sh` | 🟡 | Exists but not in settings |

---

## ⚙️ settings.json

- Valid JSON: ✅
- Duplicate hooks: None
- Safety hooks: ✅ ensure-mcp-user-scope.cjs present

---

## 🔌 MCP Config

| Issue | Detail |
|-------|--------|
| Duplicate tool: `get_transcript` | Appears in both loom-mcp and loom-library |

---

## 💀 Dead Skills

| Skill | In CLAUDE.md | In README | Action |
|-------|-------------|-----------|--------|
| `old-workflow` | ❌ | ❌ | Remove or document |
```

**Severity logic:**
- 🟢 Clean = 0 issues
- 🟡 Minor = undocumented skills, orphaned hooks only
- 🔴 Needs fixing = broken path references, invalid JSON, or missing hook files

---

## Follow-Up Actions

After presenting results, offer:
1. "Want me to fix the broken skill references?" (create stub files or correct paths)
2. "Want me to remove the dead skills?"
3. "Want me to add undocumented skills to the index?"
4. For MCP duplicates: "Want me to de-duplicate the MCP config?"

Never apply fixes without explicit confirmation.

---

## Related Skills

- `/xray` — vault content audit (wikilinks, orphans, person pages, inbox)
- `/health-check` — live MCP connectivity, Python deps, vault file existence
- `/cleanup` — filename conventions, inbox routing, Confluence links

---

## Track Usage (Silent)

Update `System/usage_log.md`.
