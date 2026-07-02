#!/bin/bash
# WAHA + n8n WhatsApp AI Chatbot - Setup Script

set -e

echo "🤖 WAHA + n8n WhatsApp AI Chatbot Setup"
echo "========================================="

# Check Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker not found. Installing..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER
    echo "✅ Docker installed. Re-login required."
    exit 1
fi

if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose not found. Installing..."
    sudo apt-get install -y docker-compose-plugin
fi

# Create .env if not exists
if [ ! -f .env ]; then
    echo "📋 Creating .env from template..."
    cp .env.example .env
    
    # Generate random API keys
    WAHA_KEY=$(openssl rand -hex 16)
    WAHA_PASS=$(openssl rand -hex 16)
    
    sed -i "s/CHANGE\.\.\.n/${WAHA_KEY}/" .env
    sed -i "s/CHANGE\.\.\.n/${WAHA_PASS}/" .env
    
    echo ""
    echo "⚠️  Please edit .env with your values:"
    echo "   - N8N_HOST (your VPS IP)"
    echo "   - WEBHOOK_URL (your VPS IP)"
    echo "   - 9ROUTER_API_KEY (your AI API key)"
    echo ""
    echo "   WAHA Dashboard: admin / ${WAHA_PASS}"
    echo ""
    read -p "Press Enter after editing .env..."
fi

# Create directories
mkdir -p waha-sessions n8n-data

# Start containers
echo "🚀 Starting containers..."
docker compose up -d

echo ""
echo "✅ Setup complete!"
echo ""
echo "📌 Next steps:"
echo "   1. Open n8n: http://YOUR_IP:5678"
echo "   2. Create n8n account"
echo "   3. Import workflow from n8n-workflow.json"
echo "   4. Activate workflow"
echo "   5. Open WAHA dashboard: http://YOUR_IP:3001/dashboard/"
echo "   6. Scan QR code"
echo "   7. Set webhook (see README.md)"
echo "   8. Test by sending 'halo' from another phone"
