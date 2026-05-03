#!/bin/bash
# Claude Code SessionEnd Hook
# Logs session end timestamp and auto-commits vault to GitHub.
#
# ⚠️ IMPORTANT: This only works in Claude Code desktop/CLI
# - Requires graceful shutdown (via `exit` command or proper quit)
# - Does NOT work in Cursor (closing window terminates process immediately)
# - For Cursor: Use /daily-review command manually before closing
#
# NOTE: Git operations run in a detached background process so this hook
# exits immediately (avoiding Claude Code's hook timeout / "Hook cancelled").

CLAUDE_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
SESSION_LEARNINGS_DIR="$CLAUDE_DIR/System/Session_Learnings"

# Claude Code SessionEnd hooks receive a JSON payload on stdin with fields:
# transcript_path, session_id, cwd, permission_mode, hook_event_name, ...
# Read it once, extract what we need. Fall back to $1 for legacy calls.
PAYLOAD=$(cat 2>/dev/null || true)
if [[ -n "$PAYLOAD" ]] && command -v jq >/dev/null 2>&1; then
    TRANSCRIPT_PATH=$(echo "$PAYLOAD" | jq -r '.transcript_path // empty' 2>/dev/null)
fi
TRANSCRIPT_PATH="${TRANSCRIPT_PATH:-$1}"

# Ensure session learnings directory exists
mkdir -p "$SESSION_LEARNINGS_DIR"

# Get today's date for the learning file
TODAY=$(date +%Y-%m-%d)
LEARNING_FILE="$SESSION_LEARNINGS_DIR/$TODAY.md"

# Create or append to today's learning file
if [[ ! -f "$LEARNING_FILE" ]]; then
    cat > "$LEARNING_FILE" <<EOF
# Session Learnings - $TODAY

Automatically captured from Claude Code sessions.

---

EOF
fi

# Log session end time and extract basic content from transcript
if [[ -n "$TRANSCRIPT_PATH" ]] && [[ -f "$TRANSCRIPT_PATH" ]]; then
    echo "## $(date +%H:%M) - Session completed" >> "$LEARNING_FILE"
    echo "" >> "$LEARNING_FILE"
    echo "**Transcript:** \`$TRANSCRIPT_PATH\`" >> "$LEARNING_FILE"
    echo "" >> "$LEARNING_FILE"

    # Extract skills used and key topics from transcript (lightweight pass)
    EXTRACTED=$(TRANSCRIPT_PATH="$TRANSCRIPT_PATH" python3 - <<'PYEOF'
import json, os, sys, re

tp = os.environ.get('TRANSCRIPT_PATH', '')
if not tp or not os.path.exists(tp):
    sys.exit(0)

skills = []
topics = []
decisions = []
actions = []
jira_tickets = set()

jira_re = re.compile(r'\b([A-Z]{2,6}-\d+)\b')
decision_re = re.compile(
    r"(decided|deciding|going with|we'll go|ship it|let's ship|"
    r"defer|made the call|chose .{1,30} over|committ?ing to|locked in|"
    r"we're going|final call|agreed to|signed off)",
    re.IGNORECASE
)
action_re = re.compile(
    r"(I'?ll\b.{5,60}|next step[s]?[:\s]|action[s]?[:\s]|"
    r"todo[:\s]|follow.?up[:\s]|will send|will share|action item)",
    re.IGNORECASE
)
# Slash commands typed by the user are recorded by the harness as
# <command-name>/skill-name</command-name> wrappers in the user message.
cmd_name_re = re.compile(r'<command-name>(/[a-z][a-z0-9-]*)</command-name>', re.IGNORECASE)

def harvest_text(text, msg_type):
    """Extract signals from a chunk of message text. Mutates the outer lists."""
    if not text:
        return
    # Slash command markers (works for both user and system-injected entries)
    for cmd in cmd_name_re.findall(text):
        entry = cmd.lower()
        if entry not in skills:
            skills.append(entry)
    if msg_type != 'user':
        return
    # Jira tickets
    for m in jira_re.findall(text):
        jira_tickets.add(m.upper())
    # Plain-text slash command (fallback for any harness that doesn't wrap)
    stripped = text.strip()
    if stripped.startswith('/') and '\n' not in stripped and len(stripped) < 60:
        if stripped not in skills:
            skills.append(stripped)
        return
    if len(text) > 80 and not text.startswith('#') and not text.startswith('|'):
        summary = text[:200].replace('\n', ' ')
        if summary not in topics:
            topics.append(summary)
        if decision_re.search(text):
            snip = text[:220].replace('\n', ' ')
            if snip not in decisions:
                decisions.append(snip)
        if action_re.search(text):
            snip = text[:220].replace('\n', ' ')
            if snip not in actions:
                actions.append(snip)

try:
    with open(tp) as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                obj = json.loads(line)
                msg_type = obj.get('type', '')
                content = obj.get('message', {}).get('content', [])
                # Content may be a plain string (common for user messages) OR a list of blocks
                if isinstance(content, str):
                    harvest_text(content, msg_type)
                    continue
                if not isinstance(content, list):
                    continue
                for block in content:
                    if not isinstance(block, dict):
                        continue
                    block_type = block.get('type', '')
                    # Assistant-side Skill tool invocations (rare path, kept for forward-compat)
                    if block_type == 'tool_use' and block.get('name') == 'Skill':
                        skill_name = block.get('input', {}).get('skill', '')
                        if skill_name:
                            entry = '/' + skill_name
                            if entry not in skills:
                                skills.append(entry)
                        continue
                    if block_type != 'text':
                        continue
                    harvest_text(block.get('text', ''), msg_type)
            except (KeyError, TypeError, AttributeError, json.JSONDecodeError):
                pass
except (IOError, OSError):
    pass

out = []
if skills:
    out.append("**Skills used:** " + ", ".join("`" + s + "`" for s in skills))
if topics:
    out.append("")
    out.append("**Topics covered:**")
    for t in topics[:4]:
        out.append("- " + t)

signals = []
if decisions:
    signals.append("  _Possible decisions — consider `/save-insight --type=decision`:_")
    for d in decisions[:3]:
        signals.append("  - " + d[:200])
if actions:
    signals.append("  _Possible commitments/actions:_")
    for a in actions[:3]:
        signals.append("  - " + a[:200])
if jira_tickets:
    signals.append("  _Jira tickets referenced:_ " + ", ".join(sorted(jira_tickets)))

if signals:
    out.append("")
    out.append("**Signals to review:**")
    out.extend(signals)

print("\n".join(out))
PYEOF
    )

    if [[ -n "$EXTRACTED" ]]; then
        echo "$EXTRACTED" >> "$LEARNING_FILE"
        echo "" >> "$LEARNING_FILE"
    fi

    # Also note any vault files modified this session (quick signal)
    MODIFIED=$(cd "$CLAUDE_DIR" && git diff --name-only HEAD 2>/dev/null | grep -E '\.md$' | grep -v '^System/' | head -6)
    if [[ -n "$MODIFIED" ]]; then
        echo "**Files touched:**" >> "$LEARNING_FILE"
        while IFS= read -r f; do
            echo "- \`$f\`" >> "$LEARNING_FILE"
        done <<< "$MODIFIED"
        echo "" >> "$LEARNING_FILE"
    fi

    echo "_Run /daily-review for full extraction._" >> "$LEARNING_FILE"
    echo "" >> "$LEARNING_FILE"
    echo "---" >> "$LEARNING_FILE"
    echo "" >> "$LEARNING_FILE"
fi

# Untriaged Loom transcripts — surface any raw transcript files modified today
# that still contain `## Full Transcript` (i.e. haven't been processed yet).
LOOM_DIR="$CLAUDE_DIR/07-Areas/Meetings/Loom_Transcripts"
if [[ -d "$LOOM_DIR" ]]; then
    UNTRIAGED=$(find "$LOOM_DIR" -type f -name "*.md" -mtime -1 -exec grep -l "## Full Transcript\|## Raw Transcript" {} \; 2>/dev/null | head -3)
    if [[ -n "$UNTRIAGED" ]]; then
        {
            echo "**⚠️ Untriaged Loom transcripts captured today:**"
            while IFS= read -r f; do
                fname=$(basename "$f")
                echo "- \`$fname\`"
            done <<< "$UNTRIAGED"
            echo ""
            echo "Run \`/process-loom-backlog\` next session to fold them in."
            echo ""
        } >> "$LEARNING_FILE"
    fi
fi

# ─── Auto-commit & push vault to GitHub ───────────────────────────────────────
# Runs in a detached background process so the hook exits immediately.
# Outcome is logged to System/.session-push.log so session-start can surface
# failures next session.
COMMIT_MSG="Auto-commit: session $(date '+%Y-%m-%d %H:%M')"
PUSH_LOG="$CLAUDE_DIR/System/.session-push.log"

nohup bash -c "
  set -u
  export GIT_TERMINAL_PROMPT=0
  export GIT_EDITOR=true
  export GIT_MERGE_AUTOEDIT=no

  cd '$CLAUDE_DIR' || exit 0

  log() { printf '%s %s\n' \"\$(date '+%Y-%m-%d %H:%M:%S')\" \"\$1\" >> '$PUSH_LOG'; }

  # Rotate log when it exceeds ~1MB (keep last 200 lines)
  if [[ -f '$PUSH_LOG' ]] && [[ \$(wc -c < '$PUSH_LOG') -gt 1048576 ]]; then
    tail -n 200 '$PUSH_LOG' > '$PUSH_LOG.tmp' && mv '$PUSH_LOG.tmp' '$PUSH_LOG'
  fi

  # Abort if repo is mid-merge or mid-rebase — manual resolution required
  if git rev-parse --verify MERGE_HEAD >/dev/null 2>&1 \\
     || [[ -d .git/rebase-merge ]] || [[ -d .git/rebase-apply ]]; then
    log 'SKIPPED: repo in merge/rebase state, manual resolution required'
    exit 0
  fi

  # Stage and commit local changes FIRST. git pull --rebase requires a clean
  # working tree, so we must commit before pulling.
  git add -A
  if ! git diff --cached --quiet; then
    if ! git commit -m '$COMMIT_MSG' -q >>'$PUSH_LOG' 2>&1; then
      log 'COMMIT FAILED: see preceding lines'
      exit 0
    fi
  fi

  # Now rebase remote changes on top of our commit
  if ! git pull --rebase origin main -q </dev/null >>'$PUSH_LOG' 2>&1; then
    log 'PULL FAILED: see preceding lines (aborting rebase)'
    git rebase --abort >/dev/null 2>&1 || true
    exit 0
  fi

  if git push origin main -q </dev/null >>'$PUSH_LOG' 2>&1; then
    log 'OK'
  else
    log \"PUSH FAILED: exit \$?\"
  fi
" >/dev/null 2>&1 &

disown $!

exit 0
