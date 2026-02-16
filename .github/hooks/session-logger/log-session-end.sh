#!/bin/bash

# Log session end event with summary statistics

set -euo pipefail

# Skip if logging disabled
if [[ "${SKIP_LOGGING:-}" == "true" ]]; then
  exit 0
fi

# Read input from Copilot
INPUT=$(cat)

# Create logs directory if it doesn't exist
mkdir -p logs/copilot

# Retrieve session ID
SESSION_ID=$(cat logs/copilot/.session-id 2>/dev/null || echo "unknown")

# Extract timestamp
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Gather summary stats
INTERACTIONS=$(wc -l < logs/copilot/interactions.log 2>/dev/null | tr -d ' ' || echo "0")
FILE_CHANGES=$(wc -l < logs/copilot/file-changes.log 2>/dev/null | tr -d ' ' || echo "0")
COMMANDS=$(wc -l < logs/copilot/commands.log 2>/dev/null | tr -d ' ' || echo "0")
DECISIONS=$(wc -l < logs/copilot/decisions.log 2>/dev/null | tr -d ' ' || echo "0")

# Log session end with summary
jq -n \
  --arg timestamp "$TIMESTAMP" \
  --arg sessionId "$SESSION_ID" \
  --argjson interactions "$INTERACTIONS" \
  --argjson fileChanges "$FILE_CHANGES" \
  --argjson commands "$COMMANDS" \
  --argjson decisions "$DECISIONS" \
  '{
    timestamp: $timestamp,
    event: "sessionEnd",
    sessionId: $sessionId,
    summary: {
      totalInteractions: $interactions,
      totalFileChanges: $fileChanges,
      totalCommands: $commands,
      totalDecisions: $decisions
    }
  }' >> logs/copilot/session.log

echo "📝 Session end logged (ID: $SESSION_ID, Interactions: $INTERACTIONS)"
exit 0
