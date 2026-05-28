#!/bin/bash

# Configuration
PROJECT_ID=""
APP_ID=""
REGION=""

echo "Fetching agents..."

# Determine endpoint based on region
ENDPOINT="discoveryengine.googleapis.com"
if [ "$REGION" != "global" ]; then
  ENDPOINT="${REGION}-discoveryengine.googleapis.com"
fi

AGENTS_RESPONSE=$(curl -s -X GET \
  -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  -H "X-Goog-User-Project: ${PROJECT_ID}" \
  "https://${ENDPOINT}/v1alpha/projects/$PROJECT_ID/locations/$REGION/collections/default_collection/engines/$APP_ID/assistants/default_assistant/agents")

# Parse out agent information
echo ""
printf "%-30s | %-30s | %-30s\n" "AGENT ID" "DISPLAY NAME" "LAST USED DATE"
printf "%-30s | %-30s | %-30s\n" "------------------------------" "------------------------------" "------------------------------"

echo "$AGENTS_RESPONSE" | jq -r '.agents[] | "\(.name)|\(.displayName)"' | while IFS='|' read -r AGENT_NAME DISPLAY_NAME; do
  # Extract just the final part of the name (e.g., "deep_research" or "166523458717279546")
  SHORT_NAME=$(basename "$AGENT_NAME")

  # Broadened Filter: Looks for logs that contain the agent's short name
  FILTER="\"$SHORT_NAME\""

  # Query Cloud Logging for the most recent log entry (limit 1)
  LAST_LOG_TIME=$(gcloud logging read "$FILTER" \
    --project="$PROJECT_ID" \
    --limit=1 \
    --format="value(timestamp)")

  # Check if a timestamp was returned
  if [ -z "$LAST_LOG_TIME" ]; then
    printf "%-30s | %-30s | %-30s\n" "$SHORT_NAME" "$DISPLAY_NAME" "No usage in current log window"
  else
    printf "%-30s | %-30s | %-30s\n" "$SHORT_NAME" "$DISPLAY_NAME" "$LAST_LOG_TIME"
  fi
done