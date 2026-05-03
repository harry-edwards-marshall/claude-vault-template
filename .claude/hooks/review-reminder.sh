#!/bin/bash
# Stop Hook — End-of-day review reminder
# Fires each time Claude finishes responding.
# If it's after 18:00 and no daily review file exists yet, prints one reminder line.

CLAUDE_DIR="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
HOUR=$(date +%H)
TODAY=$(date +%Y_%m_%d)
REVIEW_FILE="$CLAUDE_DIR/04-Daily_Priorities/${TODAY}-Daily_Review.md"

# Only remind after 6pm
if [[ "$HOUR" -ge 18 ]]; then
    if [[ ! -f "$REVIEW_FILE" ]]; then
        echo "End of day — no daily review yet. Run /daily-review to capture today."
    fi
fi

exit 0
