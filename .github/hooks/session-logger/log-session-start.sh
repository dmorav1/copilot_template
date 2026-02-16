#!/bin/bash

# Log session start event with enhanced interaction tracking

set -euo pipefail

# Skip if logging disabled
if [[ "${SKIP_LOGGING:-}" == "true" ]]; then
  exit 0
fi

# Read input from Copilot
INPUT=$(cat)

# Create logs directory if it doesn't exist
mkdir -p logs/copilot

# Generate and persist a unique session ID
SESSION_ID="session-$(date -u +%Y%m%d-%H%M%S)-$$"
echo "$SESSION_ID" > logs/copilot/.session-id

# Reset sequence number for new session
echo "0" > logs/copilot/.sequence-number

# Extract timestamp and session info
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
CWD=$(pwd)

# Log session start (use jq for proper JSON encoding)
jq -Rn \
  --arg timestamp "$TIMESTAMP" \
  --arg cwd "$CWD" \
  --arg sessionId "$SESSION_ID" \
  '{"timestamp":$timestamp,"event":"sessionStart","cwd":$cwd,"sessionId":$sessionId}' >> logs/copilot/session.log

# Log initial interaction entry marking session start
jq -n \
  --arg timestamp "$TIMESTAMP" \
  --arg sessionId "$SESSION_ID" \
  --argjson sequenceNumber 0 \
  --arg type "session-start" \
  --arg content "New AI session started" \
  --arg cwd "$CWD" \
  '{
    timestamp: $timestamp,
    sessionId: $sessionId,
    sequenceNumber: $sequenceNumber,
    type: $type,
    content: $content,
    context: { activeFile: "", taskInProgress: "Session initialization" },
    metadata: { cwd: $cwd }
  }' >> logs/copilot/interactions.log

echo "📝 Session logged (ID: $SESSION_ID)"
exit 0
