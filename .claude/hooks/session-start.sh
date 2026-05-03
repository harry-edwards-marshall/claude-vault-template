#!/bin/bash
# Claude Code SessionStart Hook
# Injects strategic hierarchy and tactical context
# For Claude Vault personal knowledge system

CLAUDE_DIR="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
PILLARS_FILE="$CLAUDE_DIR/System/pillars.yaml"
QUARTER_GOALS=$(ls -t "$CLAUDE_DIR/01-Quarter_Goals/"*.md 2>/dev/null | head -1)
WEEK_PRIORITIES=$(ls -t "$CLAUDE_DIR/03-Week_Priorities/"*.md 2>/dev/null | head -1)
TASKS_FILE="$CLAUDE_DIR/05-Tasks/Tasks.md"
LEARNINGS_DIR="$CLAUDE_DIR/08-Resources/Learnings"
SESSION_LEARNINGS_DIR="$CLAUDE_DIR/System/Session_Learnings"
MISTAKES_FILE="$LEARNINGS_DIR/Mistake_Patterns.md"
PREFERENCES_FILE="$LEARNINGS_DIR/Working_Preferences.md"
DECISION_LOG="$CLAUDE_DIR/System/Decision_Log.md"
PRD_ASSUMPTIONS="$CLAUDE_DIR/System/PRD_Assumptions.md"
CAPACITY_WINDOWS="$CLAUDE_DIR/System/Capacity_Windows.md"
RISK_REGISTER="$CLAUDE_DIR/System/Risk_Register.md"
ONBOARDING_MARKER="$CLAUDE_DIR/System/.onboarding-complete"

# Mode flags
SLIM_MODE=false
VERBOSE_MODE=false
if [[ -f "$CLAUDE_DIR/.claude/slim" ]]; then
    SLIM_MODE=true
fi
if [[ -f "$CLAUDE_DIR/.claude/verbose" ]]; then
    VERBOSE_MODE=true
fi

# Sync vault — only pull when the working tree is clean (rebase requires it).
# Unstaged edits are normal mid-Obsidian-session, so silently skip the pull
# rather than surfacing a noisy warning every start; session-end will commit them.
SYNC_WARNINGS=""
if git -C "$CLAUDE_DIR" rev-parse --is-inside-work-tree &>/dev/null; then
    if git -C "$CLAUDE_DIR" diff-index --quiet HEAD -- 2>/dev/null \
       && git -C "$CLAUDE_DIR" diff-index --quiet --cached HEAD -- 2>/dev/null; then
        PULL_ERR=$(git -C "$CLAUDE_DIR" pull --rebase origin main --quiet 2>&1)
        PULL_EXIT=$?
        if [[ $PULL_EXIT -ne 0 ]]; then
            FIRST_LINE=$(echo "$PULL_ERR" | head -1)
            SYNC_WARNINGS+="• git pull --rebase failed (exit $PULL_EXIT): ${FIRST_LINE:-no detail}"$'\n'
        fi
    fi

    # Surface last session-end push log entry if it indicates failure
    PUSH_LOG="$CLAUDE_DIR/System/.session-push.log"
    if [[ -f "$PUSH_LOG" ]]; then
        LAST_ENTRY=$(grep -E ' (OK|SKIPPED|PUSH FAILED|COMMIT FAILED|PULL FAILED)' "$PUSH_LOG" | tail -1)
        if [[ -n "$LAST_ENTRY" ]] && [[ "$LAST_ENTRY" != *" OK" ]]; then
            SYNC_WARNINGS+="• Last session-end: ${LAST_ENTRY#* }"$'\n'
        fi
    fi

    # Warn on un-pushed local commits
    UNPUSHED=$(git -C "$CLAUDE_DIR" rev-list '@{u}..HEAD' --count 2>/dev/null)
    if [[ -n "$UNPUSHED" ]] && [[ "$UNPUSHED" != "0" ]]; then
        SYNC_WARNINGS+="• $UNPUSHED local commit(s) not pushed to origin/main"$'\n'
    fi
fi

# Vault hygiene: archive stale priority files silently at session start

# Daily — keep yesterday, today, tomorrow
_today=$(date '+%Y_%m_%d')
_yesterday=$(date -v-1d '+%Y_%m_%d')
_tomorrow=$(date -v+1d '+%Y_%m_%d')
mkdir -p "$CLAUDE_DIR/04-Daily_Priorities" "$CLAUDE_DIR/09-Archives/04-Daily_Priorities"
for f in "$CLAUDE_DIR/04-Daily_Priorities/"*.md; do
  [[ ! -f "$f" ]] && continue
  fname=$(basename "$f")
  [[ "$fname" =~ ^[0-9]{4}_[0-9]{2}_[0-9]{2}- ]] || continue
  file_date="${fname:0:10}"
  if [[ "$file_date" != "$_today" && "$file_date" != "$_yesterday" && "$file_date" != "$_tomorrow" ]]; then
    mv "$f" "$CLAUDE_DIR/09-Archives/04-Daily_Priorities/"
  fi
done
[[ ! -f "$CLAUDE_DIR/04-Daily_Priorities/.gitkeep" ]] && touch "$CLAUDE_DIR/04-Daily_Priorities/.gitkeep"
unset _today _yesterday _tomorrow

# Weekly — keep this week + next week (all), last week review only
_this_week=$(date '+%Y_W%V')
_last_week=$(date -v-7d '+%Y_W%V')
_next_week=$(date -v+7d '+%Y_W%V')
mkdir -p "$CLAUDE_DIR/03-Week_Priorities" "$CLAUDE_DIR/09-Archives/03-Week_Priorities"
for f in "$CLAUDE_DIR/03-Week_Priorities/"*.md; do
  [[ ! -f "$f" ]] && continue
  fname=$(basename "$f")
  [[ "$fname" =~ ^[0-9]{4}_W[0-9] ]] || continue
  file_week="${fname:0:8}"
  if [[ "$file_week" == "$_this_week" || "$file_week" == "$_next_week" ]]; then
    continue
  elif [[ "$file_week" == "$_last_week" && "$fname" == *"Review"* ]]; then
    continue
  else
    mv "$f" "$CLAUDE_DIR/09-Archives/03-Week_Priorities/"
  fi
done
# Preserve folder in git even when empty
[[ ! -f "$CLAUDE_DIR/03-Week_Priorities/.gitkeep" ]] && touch "$CLAUDE_DIR/03-Week_Priorities/.gitkeep"
unset _this_week _last_week _next_week

# Monthly — keep this month + next month (all), last month review only
_this_month=$(date '+%Y_%m')
_last_month=$(date -v-1m '+%Y_%m')
_next_month=$(date -v+1m '+%Y_%m')
mkdir -p "$CLAUDE_DIR/02-Monthly_Priorities" "$CLAUDE_DIR/09-Archives/02-Monthly_Priorities"
for f in "$CLAUDE_DIR/02-Monthly_Priorities/"*.md; do
  [[ ! -f "$f" ]] && continue
  fname=$(basename "$f")
  [[ "$fname" == "README.md" ]] && continue
  file_month="${fname:0:7}"
  if [[ "$file_month" == "$_this_month" || "$file_month" == "$_next_month" ]]; then
    continue
  elif [[ "$file_month" == "$_last_month" && "$fname" == *"Review"* ]]; then
    continue
  else
    mv "$f" "$CLAUDE_DIR/09-Archives/02-Monthly_Priorities/"
  fi
done
[[ ! -f "$CLAUDE_DIR/02-Monthly_Priorities/.gitkeep" ]] && touch "$CLAUDE_DIR/02-Monthly_Priorities/.gitkeep"
unset _this_month _last_month _next_month

# Quarterly — keep this quarter + next quarter (all), last quarter review only
_year=$(date '+%Y')
_qnum=$(( ($(date '+%-m') - 1) / 3 + 1 ))
_this_quarter="${_year}_Q${_qnum}"
if [[ $_qnum -eq 1 ]]; then _last_quarter="$(( _year - 1 ))_Q4"
else _last_quarter="${_year}_Q$(( _qnum - 1 ))"; fi
if [[ $_qnum -eq 4 ]]; then _next_quarter="$(( _year + 1 ))_Q1"
else _next_quarter="${_year}_Q$(( _qnum + 1 ))"; fi
mkdir -p "$CLAUDE_DIR/09-Archives/01-Quarter_Goals"
for f in "$CLAUDE_DIR/01-Quarter_Goals/"*.md; do
  [[ ! -f "$f" ]] && continue
  fname=$(basename "$f")
  file_q="${fname:0:7}"
  if [[ "$file_q" == "$_this_quarter" || "$file_q" == "$_next_quarter" ]]; then
    continue
  elif [[ "$file_q" == "$_last_quarter" && "$fname" == *"Review"* ]]; then
    continue
  else
    mv "$f" "$CLAUDE_DIR/09-Archives/01-Quarter_Goals/"
  fi
done
unset _year _qnum _this_quarter _last_quarter _next_quarter

echo "=== Session Context ==="
echo ""

if [[ -n "$SYNC_WARNINGS" ]]; then
    echo "--- ⚠️ Sync Health ---"
    printf '%s' "$SYNC_WARNINGS"
    echo "Tip: check System/.session-push.log and run \`git status\` if needed."
    echo "---"
    echo ""
fi

# Skip background checks during onboarding
if [[ ! -f "$ONBOARDING_MARKER" ]]; then
    echo "⏩ Onboarding in progress - background checks disabled"
    echo ""
fi

# STRATEGIC HIERARCHY (Top-Down)

# 1. Strategic Pillars
if [[ -f "$PILLARS_FILE" ]]; then
    echo "--- Strategic Pillars ---"
    awk '/^  - id:/{getline; name=$0; getline; desc=$0; gsub(/^[[:space:]]*name: "/, "", name); gsub(/"$/, "", name); gsub(/^[[:space:]]*description: "/, "", desc); gsub(/"$/, "", desc); print "• " name " — " desc}' "$PILLARS_FILE" 2>/dev/null | head -5
    echo "---"
    echo ""
fi

# 2. Quarter Goals — titles only (default mode; skipped in slim)
if [[ "$SLIM_MODE" == "false" ]]; then
if [[ -n "$QUARTER_GOALS" ]] && [[ -f "$QUARTER_GOALS" ]]; then
    GOAL_LINES=$(grep "^### Goal [0-9]" "$QUARTER_GOALS" 2>/dev/null | sed 's/^### /• /')
    if [[ -n "$GOAL_LINES" ]]; then
        echo "--- Quarter Goals ---"
        echo "$GOAL_LINES"
        echo "---"
        echo ""
    fi
fi
fi # end default mode check for quarter goals

# 3. Weekly Priorities — top 3 titles (always shown, even in slim mode)
if [[ -n "$WEEK_PRIORITIES" ]] && [[ -f "$WEEK_PRIORITIES" ]]; then
    WEEK_TOP3=$(awk '/^## .*Top 3/,/^---$/{if(/^[1-9]\. \*\*/) print}' "$WEEK_PRIORITIES" 2>/dev/null | sed 's/^\([0-9]\)\. \*\*\([^*]*\)\*\*.*/\1. \2/' | head -3)
    if [[ -n "$WEEK_TOP3" ]]; then
        echo "--- Week Top 3 ---"
        echo "$WEEK_TOP3"
        if [[ "$VERBOSE_MODE" == "true" ]]; then
            CAPACITY=$(grep "Deep work capacity:" "$WEEK_PRIORITIES" 2>/dev/null | head -1)
            [[ -n "$CAPACITY" ]] && echo "$CAPACITY"
        fi
        echo "---"
        echo ""
    fi
fi

# 4. Urgent Tasks
if [[ -f "$TASKS_FILE" ]]; then
    URGENT=$(grep -i "P0\|urgent\|today" "$TASKS_FILE" 2>/dev/null | grep "^\- \[ \]" | head -3)
    if [[ -n "$URGENT" ]]; then
        echo "--- Urgent Tasks ---"
        echo "$URGENT"
        echo "---"
        echo ""
    fi
fi

# 5–7. Coaching context — headers only in default mode, full content in verbose mode
if [[ "$SLIM_MODE" == "false" ]]; then

# 5. Working Preferences
if [[ -f "$PREFERENCES_FILE" ]]; then
    PREF_HEADERS=$(grep "^### " "$PREFERENCES_FILE" 2>/dev/null | sed 's/^### /• /')
    if [[ -n "$PREF_HEADERS" ]]; then
        echo "--- Working Preferences ---"
        if [[ "$VERBOSE_MODE" == "true" ]]; then
            grep -A2 "^### " "$PREFERENCES_FILE" | grep -v "^--$" | head -20
        else
            echo "$PREF_HEADERS"
        fi
        echo "---"
        echo ""
    fi
fi

# 6. Active Mistake Patterns
if [[ -f "$MISTAKES_FILE" ]]; then
    PATTERN_COUNT=$(grep -c "^### " "$MISTAKES_FILE" 2>/dev/null || true)
    PATTERN_COUNT=${PATTERN_COUNT:-0}
    if [[ "$PATTERN_COUNT" -gt 0 ]]; then
        echo "--- Active Mistake Patterns ($PATTERN_COUNT) ---"
        if [[ "$VERBOSE_MODE" == "true" ]]; then
            awk '/^## Active Patterns/,/^## Resolved/' "$MISTAKES_FILE" | grep -A2 "^### " | grep -v "^--$" | head -15
        else
            awk '/^## Active Patterns/,/^## Resolved/' "$MISTAKES_FILE" | grep "^### " | sed 's/^### /• /' | head -5
        fi
        echo "---"
        echo ""
    fi
fi

# 7. Recent Session Learnings — latest file names only (not content)
if [[ -d "$SESSION_LEARNINGS_DIR" ]]; then
    RECENT_FILES=$(ls -t "$SESSION_LEARNINGS_DIR"/*.md 2>/dev/null | head -3 | xargs -I{} basename {} .md 2>/dev/null | tr '\n' ', ' | sed 's/, $//')
    if [[ -n "$RECENT_FILES" ]]; then
        echo "--- Recent Learnings ---"
        echo "Sessions: $RECENT_FILES"
        if [[ "$VERBOSE_MODE" == "true" ]]; then
            LATEST=$(ls -t "$SESSION_LEARNINGS_DIR"/*.md 2>/dev/null | head -1)
            [[ -f "$LATEST" ]] && grep "^## " "$LATEST" 2>/dev/null | head -5 | sed 's/^## /• /'
        fi
        echo "---"
        echo ""
    fi
fi

fi # end slim mode check for coaching context

# 7.5 Decisions due for revisit (B1) — only outside slim mode
if [[ "$SLIM_MODE" != "true" && -f "$DECISION_LOG" ]]; then
    TODAY_ISO=$(date +%Y-%m-%d)
    # Decision_Log.md table format: | Date | Decision | Options | Rationale | Assumption | Reversal | Validation Date | Artefacts | Outcome |
    # Surface rows where Validation Date is non-empty, ≤ today, and Outcome is empty/—
    OVERDUE_DECISIONS=$(awk -F'|' -v today="$TODAY_ISO" '
        /^\|[^-|]/ && NF >= 10 {
            decision = $3; gsub(/^ +| +$/, "", decision)
            validation = $8; gsub(/^ +| +$/, "", validation)
            outcome = $10; gsub(/^ +| +$/, "", outcome)
            if (validation ~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/ && validation <= today && (outcome == "" || outcome == "—" || outcome == "-")) {
                printf "• %s (revisit-by %s)\n", substr(decision, 1, 80), validation
            }
        }
    ' "$DECISION_LOG" | head -3)
    if [[ -n "$OVERDUE_DECISIONS" ]]; then
        echo "--- Decisions Due for Revisit ---"
        echo "$OVERDUE_DECISIONS"
        echo "Tip: revisit and update Outcome column in System/Decision_Log.md"
        echo "---"
        echo ""
    fi
fi

# 7.6 Active capacity window (C2) — surface always (even in slim) when active
if [[ -f "$CAPACITY_WINDOWS" ]]; then
    TODAY_ISO=$(date +%Y-%m-%d)
    # Capacity_Windows.md table: | Start | End | Capacity | Reason | Notes |
    ACTIVE_WINDOW=$(awk -F'|' -v today="$TODAY_ISO" '
        /^\|[^-|]/ && NF >= 6 {
            start = $2; gsub(/^ +| +$/, "", start)
            end = $3; gsub(/^ +| +$/, "", end)
            capacity = $4; gsub(/^ +| +$/, "", capacity)
            reason = $5; gsub(/^ +| +$/, "", reason)
            if (start ~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/ && end ~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/ && start <= today && today <= end) {
                printf "• %s capacity (%s) until %s\n", capacity, reason, end
            }
        }
    ' "$CAPACITY_WINDOWS" | head -2)
    if [[ -n "$ACTIVE_WINDOW" ]]; then
        echo "--- Active Capacity Window ---"
        echo "$ACTIVE_WINDOW"
        echo "Tip: /daily-plan and /week-plan apply caps automatically. See System/Capacity_Windows.md for context."
        echo "---"
        echo ""
    fi
fi

# 7.65 Risk register triggers in next 7 days — surface always (even in slim) when active
if [[ -f "$RISK_REGISTER" ]]; then
    TODAY_ISO=$(date +%Y-%m-%d)
    TRIGGER_HORIZON=$(date -v+7d +%Y-%m-%d)
    # Risk_Register.md table: | Risk ID | Pillar | Description | Trigger Date | Owner | Likelihood | Impact | Mitigation | Last Reviewed | Status |
    UPCOMING_RISKS=$(awk -F'|' -v today="$TODAY_ISO" -v horizon="$TRIGGER_HORIZON" '
        /^\|[^-|]/ && NF >= 11 {
            id = $2; gsub(/^ +| +$/, "", id)
            description = $4; gsub(/^ +| +$/, "", description)
            trigger = $5; gsub(/^ +| +$/, "", trigger)
            status = $11; gsub(/^ +| +$/, "", status)
            if (status == "open" && trigger ~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/ && trigger <= horizon) {
                printf "• %s — %s (trigger %s)\n", id, substr(description, 1, 70), trigger
            }
        }
    ' "$RISK_REGISTER" | head -3)
    if [[ -n "$UPCOMING_RISKS" ]]; then
        echo "--- Risks Triggering in Next 7 Days ---"
        echo "$UPCOMING_RISKS"
        echo "Tip: run /risk-register to review or update. See System/Risk_Register.md for full register."
        echo "---"
        echo ""
    fi
fi

# 7.7 PRD assumptions due for validation (B2) — only outside slim mode
if [[ "$SLIM_MODE" != "true" && -f "$PRD_ASSUMPTIONS" ]]; then
    TODAY_ISO=$(date +%Y-%m-%d)
    # PRD_Assumptions.md table: | Created | Feature | Assumption | Type | How to Validate | Validation Date | Outcome |
    OVERDUE_ASSUMPTIONS=$(awk -F'|' -v today="$TODAY_ISO" '
        /^\|[^-|]/ && NF >= 9 {
            feature = $3; gsub(/^ +| +$/, "", feature)
            assumption = $4; gsub(/^ +| +$/, "", assumption)
            validation = $7; gsub(/^ +| +$/, "", validation)
            outcome = $8; gsub(/^ +| +$/, "", outcome)
            if (validation ~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/ && validation <= today && (outcome == "" || outcome == "—" || outcome == "-")) {
                printf "• %s — %s (validate-by %s)\n", feature, substr(assumption, 1, 60), validation
            }
        }
    ' "$PRD_ASSUMPTIONS" | head -3)
    if [[ -n "$OVERDUE_ASSUMPTIONS" ]]; then
        echo "--- PRD Assumptions Due for Validation ---"
        echo "$OVERDUE_ASSUMPTIONS"
        echo "Tip: confirm with data, then update Outcome in System/PRD_Assumptions.md"
        echo "---"
        echo ""
    fi
fi

# 7.8 Aging email snapshot — surface when critical/overdue emails exist or snapshot is stale
EMAIL_TRACKER="$CLAUDE_DIR/System/Email_Age_Tracker.md"
if [[ -f "$EMAIL_TRACKER" ]]; then
    TODAY_ISO=$(date +%Y-%m-%d)

    # Parse "Last updated: YYYY-MM-DD" from the Snapshot section
    SNAP_DATE=$(grep -m1 "^Last updated:" "$EMAIL_TRACKER" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}')
    SNAP_STALE=false
    if [[ -z "$SNAP_DATE" || "$SNAP_DATE" < "$TODAY_ISO" ]]; then
        SNAP_STALE=true
    fi

    # Count rows by tier — Active table columns: Folder|Subject|Sender|Received|Age|Tier|Theme ($7 with leading pipe)
    CRITICAL_COUNT=$(awk -F'|' '/^\|[^-|]/ && NF >= 8 { tier=$7; gsub(/^ +| +$/,"",tier); if(tier=="critical") count++ } END{print count+0}' "$EMAIL_TRACKER")
    OVERDUE_COUNT=$(awk -F'|' '/^\|[^-|]/ && NF >= 8 { tier=$7; gsub(/^ +| +$/,"",tier); if(tier=="overdue") count++ } END{print count+0}' "$EMAIL_TRACKER")
    AGING_COUNT=$(awk -F'|' '/^\|[^-|]/ && NF >= 8 { tier=$7; gsub(/^ +| +$/,"",tier); if(tier=="aging") count++ } END{print count+0}' "$EMAIL_TRACKER")

    # Oldest critical email for at-a-glance context
    OLDEST_CRITICAL=$(awk -F'|' '/^\|[^-|]/ && NF >= 8 {
        tier=$7; gsub(/^ +| +$/,"",tier)
        age=$6; gsub(/^ +| +$/,"",age)
        subj=$3; gsub(/^ +| +$/,"",subj)
        folder=$2; gsub(/^ +| +$/,"",folder)
        if(tier=="critical" && age+0 > max+0) { max=age+0; label=folder " — " subj " (" age "d)" }
    } END{print label}' "$EMAIL_TRACKER")

    # Show block when: critical or overdue items exist, OR snapshot is stale
    if [[ "$CRITICAL_COUNT" -gt 0 || "$OVERDUE_COUNT" -gt 0 || "$SNAP_STALE" == "true" ]]; then
        echo "--- 📬 Aging Emails ---"
        if [[ "$SNAP_STALE" == "true" && -n "$SNAP_DATE" ]]; then
            echo "⚠️  Snapshot from $SNAP_DATE — run /email-triage to refresh"
        elif [[ "$SNAP_STALE" == "true" ]]; then
            echo "⚠️  No triage run yet — run /email-triage to baseline your inbox"
        fi
        if [[ "$CRITICAL_COUNT" -gt 0 || "$OVERDUE_COUNT" -gt 0 || "$AGING_COUNT" -gt 0 ]]; then
            echo "Critical (14d+): $CRITICAL_COUNT · Overdue (7-13d): $OVERDUE_COUNT · Aging (3-6d): $AGING_COUNT"
        fi
        if [[ -n "$OLDEST_CRITICAL" ]]; then
            echo "Oldest critical: $OLDEST_CRITICAL"
        fi
        echo "Tip: /email-triage for full theme analysis"
        echo "---"
        echo ""
    fi
fi


# 8. New Vault Welcome (if < 7 days old and Phase 2 not completed)
if [[ -f "$ONBOARDING_MARKER" ]]; then
    AGE_CHECK=$(find "$ONBOARDING_MARKER" -mtime -7 2>/dev/null)
    if [[ -n "$AGE_CHECK" ]]; then
        PHASE2_DONE=$(grep '"phase2_completed": true' "$ONBOARDING_MARKER" 2>/dev/null)
        if [[ -z "$PHASE2_DONE" ]]; then
            echo "--- 👋 Welcome! ---"
            echo "You're probably wondering what to do next..."
            echo "Try: /getting-started"
            echo "---"
            echo ""
        fi
    fi
fi

echo "=== End Session Context ==="
