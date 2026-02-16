#!/bin/bash

# Log an architectural or design decision to logs/copilot/decisions.log
# Usage:
#   log-decision.sh --decision <decision> --rationale <rationale> [--alternatives <alt1,alt2>] [--context <context>] [--category <category>]

set -euo pipefail

if [[ "${SKIP_LOGGING:-}" == "true" ]]; then
  exit 0
fi

DECISION=""
RATIONALE=""
ALTERNATIVES=""
CONTEXT=""
CATEGORY="implementation"
SESSION_ID="${SESSION_ID:-$(cat logs/copilot/.session-id 2>/dev/null || echo "unknown")}"
LOG_DIR="logs/copilot"
LOG_FILE="$LOG_DIR/decisions.log"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --decision) DECISION="$2"; shift 2 ;;
    --rationale) RATIONALE="$2"; shift 2 ;;
    --alternatives) ALTERNATIVES="$2"; shift 2 ;;
    --context) CONTEXT="$2"; shift 2 ;;
    --category) CATEGORY="$2"; shift 2 ;;
    --session-id) SESSION_ID="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$DECISION" || -z "$RATIONALE" ]]; then
  echo "Usage: log-decision.sh --decision <decision> --rationale <rationale>" >&2
  exit 1
fi

mkdir -p "$LOG_DIR"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

jq -n \
  --arg timestamp "$TIMESTAMP" \
  --arg sessionId "$SESSION_ID" \
  --arg decision "$DECISION" \
  --arg rationale "$RATIONALE" \
  --arg alternatives "$ALTERNATIVES" \
  --arg context "$CONTEXT" \
  --arg category "$CATEGORY" \
  '{
    timestamp: $timestamp,
    sessionId: $sessionId,
    decision: $decision,
    rationale: $rationale,
    alternatives: ($alternatives | split(",") | map(select(. != ""))),
    context: $context,
    category: $category
  }' >> "$LOG_FILE"

echo "✅ Decision logged: $DECISION"
