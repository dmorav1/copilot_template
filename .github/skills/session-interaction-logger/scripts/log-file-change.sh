#!/bin/bash

# Log a file change event to logs/copilot/file-changes.log
# Usage:
#   log-file-change.sh --action <create|modify|delete> --file <path> --reason <reason> [--lines-added <n>] [--lines-removed <n>] [--diff-summary <summary>]

set -euo pipefail

if [[ "${SKIP_LOGGING:-}" == "true" ]]; then
  exit 0
fi

ACTION=""
FILE_PATH=""
REASON=""
LINES_ADDED=0
LINES_REMOVED=0
DIFF_SUMMARY=""
SESSION_ID="${SESSION_ID:-$(cat logs/copilot/.session-id 2>/dev/null || echo "unknown")}"
LOG_DIR="logs/copilot"
LOG_FILE="$LOG_DIR/file-changes.log"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --action) ACTION="$2"; shift 2 ;;
    --file) FILE_PATH="$2"; shift 2 ;;
    --reason) REASON="$2"; shift 2 ;;
    --lines-added) LINES_ADDED="$2"; shift 2 ;;
    --lines-removed) LINES_REMOVED="$2"; shift 2 ;;
    --diff-summary) DIFF_SUMMARY="$2"; shift 2 ;;
    --session-id) SESSION_ID="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$ACTION" || -z "$FILE_PATH" || -z "$REASON" ]]; then
  echo "Usage: log-file-change.sh --action <action> --file <path> --reason <reason>" >&2
  exit 1
fi

mkdir -p "$LOG_DIR"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

jq -n \
  --arg timestamp "$TIMESTAMP" \
  --arg sessionId "$SESSION_ID" \
  --arg action "$ACTION" \
  --arg filePath "$FILE_PATH" \
  --arg reason "$REASON" \
  --argjson linesAdded "$LINES_ADDED" \
  --argjson linesRemoved "$LINES_REMOVED" \
  --arg diffSummary "$DIFF_SUMMARY" \
  '{
    timestamp: $timestamp,
    sessionId: $sessionId,
    action: $action,
    filePath: $filePath,
    reason: $reason,
    linesAdded: $linesAdded,
    linesRemoved: $linesRemoved,
    diffSummary: $diffSummary
  }' >> "$LOG_FILE"

echo "✅ File change logged: $ACTION $FILE_PATH"
