#!/bin/bash

set -e

# Configuration
NATS_SERVER="${NATS_SERVER:-nats://127.0.0.1:4222}"
NATS_USER="${NATS_USER:-admin}"
NATS_PASSWORD="${NATS_PASSWORD:-admin}"
NATS_SUBJECT="${NATS_SUBJECT:-first}"

# Generate timestamp for event ID
TIMESTAMP=$(date -u +"%Y%m%d%H%M%S")
TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Generate or use provided customer ID
ID="${ID:-$(uuidgen | tr '[:upper:]' '[:lower:]')}"

# Generate CloudEvent JSON
CLOUDEVENT_JSON=$(cat << EOF
{
  "specversion": "1.0",
  "type": "disco.knapscen.first",
  "source": "knapscen.disco",
  "subject": "${ID}",
  "id": "evt-${TIMESTAMP}",
  "time": "${TIME}",
  "datacontenttype": "application/json",
  "data": {
    "subject": "second"
  }
}
EOF
)

# Print event details
echo "=================================================="
echo "Publishing Event"
echo "=================================================="
echo "NATS Server:   ${NATS_SERVER}"
echo "NATS Subject:  ${NATS_SUBJECT}"
echo "ID:   ${ID}"
echo "Event ID:      evt-customer-${TIMESTAMP}"
echo "Timestamp:     $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
echo "=================================================="
echo ""
echo "CloudEvent JSON:"
echo "${CLOUDEVENT_JSON}" | jq '.'
echo ""
echo "=================================================="

# Publish to NATS
echo "Publishing to NATS..."
nats pub "${NATS_SUBJECT}" "${CLOUDEVENT_JSON}" \
  --server="${NATS_SERVER}" \
  --user="${NATS_USER}" \
  --password="${NATS_PASSWORD}"

# Check if publish was successful
if [ $? -eq 0 ]; then
  echo "✅ Successfully published event!"
else
  echo "❌ Failed to publish event to NATS"
  exit 1
fi