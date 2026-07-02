#!/bin/bash
# Set WAHA webhook to n8n

WEBHOOK_URL=${1:-"http://n8n:5678/webhook/whatsapp-incoming"}
WAHA_API_KEY=${2:-$(grep WAHA_API_KEY .env | cut -d= -f2)}
WAHA_URL=${3:-"http://localhost:3001"}

echo "Setting webhook: $WEBHOOK_URL"

curl -s -X PUT "$WAHA_URL/api/sessions/default" \
  -H "X-Api-Key: $WAHA_API_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"config\": {
      \"webhooks\": [{
        \"url\": \"$WEBHOOK_URL\",
        \"events\": [\"message\"],
        \"retries\": {\"policy\": \"constant\", \"delaySeconds\": 2, \"attempts\": 3}
      }]
    }
  }" | python3 -m json.tool

echo ""
echo "✅ Webhook set!"
