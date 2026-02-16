#!/bin/bash

# Log a detailed interaction entry to logs/copilot/interactions.log
# Usage:
#   log-interaction.sh --type <type> --content <content> [--active-file <file>] [--session-id <id>] [--tools-used <tools>] [--files-referenced <files>] [--task <task>]

set -euo pipefail

# Skip if logging disabled
if [[ "${SKIP_LOGGING:-}" == "true" ]]; then
  exit 0
fi

# Defaults
TYPE=""
CONTENT=""
ACTIVE_FILE=""
SESSION_ID="${SESSION_ID:-$(cat logs/copilot/.session-id 2>/dev/null || echo "unknown")}"
TOOLS_USED=""
FILES_REFERENCED=""
TASK=""
LOG_DIR="logs/copilot"
LOG_FILE="$LOG_DIR/interactions.log"
SEQ_FILE="$LOG_DIR/.sequence-number"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    --type)
      TYPE="$2"
      shift 2
      ;;
    --content)
      CONTENT="$2"
      shift 2
      ;;
    --active-file)
      ACTIVE_FILE="$2"
      shift 2
      ;;
    --session-id)
      SESSION_ID="$2"
      shift 2
      ;;
    --tools-used)
      TOOLS_USED="$2"
      shift 2
      ;;
    --files-referenced)
      FILES_REFERENCED="$2"
      shift 2
      ;;
    --task)
      TASK="$2"
      shift 2
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

# Validate required args
if [[ -z "$TYPE" || -z "$CONTENT" ]]; then
  echo "Usage: log-interaction.sh --type <type> --content <content>" >&2
  exit 1
fi

# Ensure log directory exists
mkdir -p "$LOG_DIR"

# Get and increment sequence number
if [[ -f "$SEQ_FILE" ]]; then
  SEQ=$(cat "$SEQ_FILE")
  SEQ=$((SEQ + 1))
else
  SEQ=1
fi
echo "$SEQ" > "$SEQ_FILE"

# Timestamp
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Build JSON entry using jq for proper escaping
jq -n \
  --arg timestamp "$TIMESTAMP" \
  --arg sessionId "$SESSION_ID" \
  --argjson sequenceNumber "$SEQ" \
  --arg type "$TYPE" \
  --arg content "$CONTENT" \
  --arg activeFile "$ACTIVE_FILE" \
  --arg task "$TASK" \
  --arg toolsUsed "$TOOLS_USED" \
  --arg filesReferenced "$FILES_REFERENCED" \
  '{
    timestamp: $timestamp,
    sessionId: $sessionId,
    sequenceNumber: $sequenceNumber,
    type: $type,
    content: $content,
    context: {
      activeFile: $activeFile,
      taskInProgress: $task
    },
    metadata: {
      toolsUsed: ($toolsUsed | split(",") | map(select(. != ""))),
      filesReferenced: ($filesReferenced | split(",") | map(select(. != "")))
    }
  }' >> "$LOG_FILE"

echo "✅ Interaction #$SEQ logged ($TYPE)"
