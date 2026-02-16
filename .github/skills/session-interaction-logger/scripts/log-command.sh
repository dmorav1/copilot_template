#!/bin/bash

# Log a terminal command execution to logs/copilot/commands.log
# Usage:
#   log-command.sh --command <cmd> --purpose <purpose> [--exit-code <n>] [--output-summary <summary>] [--duration <duration>]

set -euo pipefail

if [[ "${SKIP_LOGGING:-}" == "true" ]]; then
  exit 0
fi

COMMAND=""
PURPOSE=""
EXIT_CODE=0
OUTPUT_SUMMARY=""
DURATION=""
SESSION_ID="${SESSION_ID:-$(cat logs/copilot/.session-id 2>/dev/null || echo "unknown")}"
LOG_DIR="logs/copilot"
LOG_FILE="$LOG_DIR/commands.log"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --command) COMMAND="$2"; shift 2 ;;
    --purpose) PURPOSE="$2"; shift 2 ;;
    --exit-code) EXIT_CODE="$2"; shift 2 ;;
    --output-summary) OUTPUT_SUMMARY="$2"; shift 2 ;;
    --duration) DURATION="$2"; shift 2 ;;
    --session-id) SESSION_ID="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$COMMAND" || -z "$PURPOSE" ]]; then
  echo "Usage: log-command.sh --command <cmd> --purpose <purpose>" >&2
  exit 1
fi

mkdir -p "$LOG_DIR"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

jq -n \
  --arg timestamp "$TIMESTAMP" \
  --arg sessionId "$SESSION_ID" \
  --arg command "$COMMAND" \
  --arg purpose "$PURPOSE" \
  --argjson exitCode "$EXIT_CODE" \
  --arg outputSummary "$OUTPUT_SUMMARY" \
  --arg duration "$DURATION" \
  '{
    timestamp: $timestamp,
    sessionId: $sessionId,
    command: $command,
    purpose: $purpose,
    exitCode: $exitCode,
    outputSummary: $outputSummary,
    duration: $duration
  }' >> "$LOG_FILE"

echo "✅ Command logged: $COMMAND"
