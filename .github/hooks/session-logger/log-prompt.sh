#!/bin/bash

# Log user prompt submission with full content capture

set -euo pipefail

# Skip if logging disabled
if [[ "${SKIP_LOGGING:-}" == "true" ]]; then
  exit 0
fi

# Read input from Copilot (contains prompt info as JSON)
INPUT=$(cat)

# Create logs directory if it doesn't exist
mkdir -p logs/copilot

# Retrieve session ID
SESSION_ID=$(cat logs/copilot/.session-id 2>/dev/null || echo "unknown")

# Extract timestamp
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Log prompt event (original behavior)
echo "{\"timestamp\":\"$TIMESTAMP\",\"event\":\"userPromptSubmitted\",\"level\":\"${LOG_LEVEL:-INFO}\",\"sessionId\":\"$SESSION_ID\"}" >> logs/copilot/prompts.log

# Also log the full prompt as an interaction for the detailed audit trail
# Increment sequence number
SEQ_FILE="logs/copilot/.sequence-number"
if [[ -f "$SEQ_FILE" ]]; then
  SEQ=$(cat "$SEQ_FILE")
  SEQ=$((SEQ + 1))
else
  SEQ=1
fi
echo "$SEQ" > "$SEQ_FILE"

# Extract prompt content from the hook input (if available)
PROMPT_CONTENT=$(echo "$INPUT" | jq -r '.userMessage // .prompt // "Prompt content not captured by hook"' 2>/dev/null || echo "Prompt submitted (content not available via hook)")

jq -n \
  --arg timestamp "$TIMESTAMP" \
  --arg sessionId "$SESSION_ID" \
  --argjson sequenceNumber "$SEQ" \
  --arg type "user-prompt" \
  --arg content "$PROMPT_CONTENT" \
  '{
    timestamp: $timestamp,
    sessionId: $sessionId,
    sequenceNumber: $sequenceNumber,
    type: $type,
    content: $content,
    context: { activeFile: "", taskInProgress: "" },
    metadata: { source: "hook-auto-capture" }
  }' >> logs/copilot/interactions.log

exit 0
