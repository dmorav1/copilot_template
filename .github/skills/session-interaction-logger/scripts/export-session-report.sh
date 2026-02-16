#!/bin/bash

# Export a comprehensive session report as Markdown
# Reads all log files from logs/copilot/ and generates a human-readable report
# Output: logs/copilot/session-report.md

set -euo pipefail

LOG_DIR="logs/copilot"
REPORT="$LOG_DIR/session-report.md"

if [[ ! -d "$LOG_DIR" ]]; then
  echo "❌ No logs directory found at $LOG_DIR" >&2
  exit 1
fi

# Helper: count lines in a file (0 if missing)
count_lines() {
  if [[ -f "$1" ]]; then
    wc -l < "$1" | tr -d ' '
  else
    echo "0"
  fi
}

# Start report
cat > "$REPORT" << 'HEADER'
# AI Interaction Session Report

> Auto-generated audit trail of all AI-assisted development interactions.
> This report documents prompts, responses, decisions, file changes, and commands
> executed during the development of this project.

---

HEADER

# --- Session Info ---
echo "## Session Timeline" >> "$REPORT"
echo "" >> "$REPORT"

if [[ -f "$LOG_DIR/session.log" ]]; then
  echo "| Timestamp | Event | Details |" >> "$REPORT"
  echo "|-----------|-------|---------|" >> "$REPORT"
  while IFS= read -r line; do
    TS=$(echo "$line" | jq -r '.timestamp // "N/A"')
    EVENT=$(echo "$line" | jq -r '.event // "N/A"')
    CWD=$(echo "$line" | jq -r '.cwd // ""')
    if [[ -n "$CWD" ]]; then
      echo "| $TS | $EVENT | cwd: \`$CWD\` |" >> "$REPORT"
    else
      echo "| $TS | $EVENT | — |" >> "$REPORT"
    fi
  done < "$LOG_DIR/session.log"
  echo "" >> "$REPORT"
else
  echo "_No session events recorded._" >> "$REPORT"
  echo "" >> "$REPORT"
fi

# --- Summary Stats ---
echo "## Summary Statistics" >> "$REPORT"
echo "" >> "$REPORT"
INTERACTIONS=$(count_lines "$LOG_DIR/interactions.log")
FILE_CHANGES=$(count_lines "$LOG_DIR/file-changes.log")
COMMANDS=$(count_lines "$LOG_DIR/commands.log")
DECISIONS=$(count_lines "$LOG_DIR/decisions.log")
PROMPTS=$(count_lines "$LOG_DIR/prompts.log")

echo "| Metric | Count |" >> "$REPORT"
echo "|--------|-------|" >> "$REPORT"
echo "| Total Interactions | $INTERACTIONS |" >> "$REPORT"
echo "| Prompt Events | $PROMPTS |" >> "$REPORT"
echo "| File Changes | $FILE_CHANGES |" >> "$REPORT"
echo "| Commands Executed | $COMMANDS |" >> "$REPORT"
echo "| Decisions Documented | $DECISIONS |" >> "$REPORT"
echo "" >> "$REPORT"

# --- Interactions ---
echo "## Interactions" >> "$REPORT"
echo "" >> "$REPORT"

if [[ -f "$LOG_DIR/interactions.log" ]]; then
  while IFS= read -r line; do
    SEQ=$(echo "$line" | jq -r '.sequenceNumber // "?"')
    TS=$(echo "$line" | jq -r '.timestamp // "N/A"')
    TYPE=$(echo "$line" | jq -r '.type // "unknown"')
    CONTENT=$(echo "$line" | jq -r '.content // ""')
    ACTIVE=$(echo "$line" | jq -r '.context.activeFile // ""')
    TASK=$(echo "$line" | jq -r '.context.taskInProgress // ""')
    TOOLS=$(echo "$line" | jq -r '(.metadata.toolsUsed // []) | join(", ")')

    echo "### #$SEQ — \`$TYPE\` ($TS)" >> "$REPORT"
    echo "" >> "$REPORT"
    if [[ -n "$TASK" ]]; then
      echo "**Task:** $TASK" >> "$REPORT"
      echo "" >> "$REPORT"
    fi
    if [[ -n "$ACTIVE" ]]; then
      echo "**Active File:** \`$ACTIVE\`" >> "$REPORT"
      echo "" >> "$REPORT"
    fi
    echo "$CONTENT" >> "$REPORT"
    echo "" >> "$REPORT"
    if [[ -n "$TOOLS" ]]; then
      echo "_Tools used: $TOOLS_" >> "$REPORT"
      echo "" >> "$REPORT"
    fi
    echo "---" >> "$REPORT"
    echo "" >> "$REPORT"
  done < "$LOG_DIR/interactions.log"
else
  echo "_No interactions recorded._" >> "$REPORT"
  echo "" >> "$REPORT"
fi

# --- Decisions ---
echo "## Architectural & Design Decisions" >> "$REPORT"
echo "" >> "$REPORT"

if [[ -f "$LOG_DIR/decisions.log" ]]; then
  echo "| # | Decision | Rationale | Category | Alternatives |" >> "$REPORT"
  echo "|---|----------|-----------|----------|--------------|" >> "$REPORT"
  N=1
  while IFS= read -r line; do
    DEC=$(echo "$line" | jq -r '.decision // ""')
    RAT=$(echo "$line" | jq -r '.rationale // ""')
    CAT=$(echo "$line" | jq -r '.category // ""')
    ALT=$(echo "$line" | jq -r '(.alternatives // []) | join("; ")')
    echo "| $N | $DEC | $RAT | $CAT | $ALT |" >> "$REPORT"
    N=$((N + 1))
  done < "$LOG_DIR/decisions.log"
  echo "" >> "$REPORT"
else
  echo "_No decisions recorded._" >> "$REPORT"
  echo "" >> "$REPORT"
fi

# --- File Changes ---
echo "## File Changes" >> "$REPORT"
echo "" >> "$REPORT"

if [[ -f "$LOG_DIR/file-changes.log" ]]; then
  echo "| Timestamp | Action | File | Reason | +/- Lines |" >> "$REPORT"
  echo "|-----------|--------|------|--------|-----------|" >> "$REPORT"
  while IFS= read -r line; do
    TS=$(echo "$line" | jq -r '.timestamp // "N/A"')
    ACT=$(echo "$line" | jq -r '.action // ""')
    FP=$(echo "$line" | jq -r '.filePath // ""')
    RSN=$(echo "$line" | jq -r '.reason // ""')
    LA=$(echo "$line" | jq -r '.linesAdded // 0')
    LR=$(echo "$line" | jq -r '.linesRemoved // 0')
    echo "| $TS | $ACT | \`$FP\` | $RSN | +$LA/-$LR |" >> "$REPORT"
  done < "$LOG_DIR/file-changes.log"
  echo "" >> "$REPORT"
else
  echo "_No file changes recorded._" >> "$REPORT"
  echo "" >> "$REPORT"
fi

# --- Commands ---
echo "## Commands Executed" >> "$REPORT"
echo "" >> "$REPORT"

if [[ -f "$LOG_DIR/commands.log" ]]; then
  echo "| Timestamp | Command | Purpose | Exit Code | Output Summary |" >> "$REPORT"
  echo "|-----------|---------|---------|-----------|----------------|" >> "$REPORT"
  while IFS= read -r line; do
    TS=$(echo "$line" | jq -r '.timestamp // "N/A"')
    CMD=$(echo "$line" | jq -r '.command // ""')
    PUR=$(echo "$line" | jq -r '.purpose // ""')
    EC=$(echo "$line" | jq -r '.exitCode // "?"')
    OS=$(echo "$line" | jq -r '.outputSummary // ""')
    echo "| $TS | \`$CMD\` | $PUR | $EC | $OS |" >> "$REPORT"
  done < "$LOG_DIR/commands.log"
  echo "" >> "$REPORT"
else
  echo "_No commands recorded._" >> "$REPORT"
  echo "" >> "$REPORT"
fi

# --- Footer ---
cat >> "$REPORT" << FOOTER
---

_Report generated on $(date -u +"%Y-%m-%dT%H:%M:%SZ")_
_Log source: \`$LOG_DIR/\`_
FOOTER

echo "✅ Session report exported to $REPORT"
