#!/bin/bash
# Test send message via WAHA

CHAT_ID=${1:-"628XXXXXXXXX@c.us"}
TEXT=${2:-"Hello from bot!"}
WAHA_API_KEY=${3:-$(grep WAHA_API_KEY .env | cut -d= -f2)}
WAHA_URL=${4:-"http://localhost:3001"}

echo "Sending to $CHAT_ID: $TEXT"

curl -s -X POST "$WAHA_URL/api/sendText" \
  -H "X-Api-Key: $WAHA_API_KEY" \
  -H "Content-Type: application/json" \
  -d "{\"chatId\": \"$CHAT_ID\", \"text\": \"$TEXT\", \"session\": \"default\"}" | python3 -m json.tool
