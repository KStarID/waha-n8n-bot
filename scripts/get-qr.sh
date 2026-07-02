#!/bin/bash
# Get WAHA QR code

WAHA_API_KEY=${1:-$(grep WAHA_API_KEY .env | cut -d= -f2)}
WAHA_URL=${2:-"http://localhost:3001"}

curl -s "$WAHA_URL/api/default/auth/qr" \
  -H "X-Api-Key: $WAHA_API_KEY" \
  -o /tmp/waha-qr.png

echo "QR saved to /tmp/waha-qr.png"
echo "Open with: xdg-open /tmp/waha-qr.png"
