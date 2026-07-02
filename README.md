# 🤖 WAHA + n8n WhatsApp AI Chatbot

WhatsApp auto-reply bot dengan AI chatbot menggunakan **WAHA** (WhatsApp HTTP API) + **n8n** (workflow automation) + **9router** (AI API).

## 📋 Fitur

- ✅ Auto-reply keyword (halo, jam berapa, terima kasih)
- ✅ AI chatbot untuk pesan lainnya (via 9router API)
- ✅ NOWEB engine (hemat CPU, gak pakai Chromium)
- ✅ Webhook-based architecture
- ✅ Dashboard n8n untuk monitor & edit workflow
- ✅ Docker Compose one-click deploy

## 🏗️ Arsitektur

```
WhatsApp User
     │
     ▼
┌─────────┐     Webhook      ┌─────┐     HTTP Request     ┌──────────┐
│  WAHA   │ ───────────────► │ n8n │ ──────────────────── │ 9router  │
│ (NOWEB) │ ◄─────────────── │     │ ◄──────────────────── │ (AI API) │
└─────────┘    sendText API   └─────┘   AI Response         └──────────┘
```

**Flow:**
1. Pesan masuk → WAHA terima → Webhook ke n8n
2. n8n cek keyword (halo/jam/thanks) → reply fixed
3. Kalau bukan keyword → kirim ke 9router AI → reply AI

## 🚀 Quick Start

### Prerequisites

- VPS/Linux dengan Docker & Docker Compose
- Nomor WhatsApp aktif
- API key 9router (atau API OpenAI-compatible lainnya)

### 1. Clone & Setup

```bash
# Clone repo
git clone https://github.com/USERNAME/waha-n8n-bot.git
cd waha-n8n-bot

# Copy environment file
cp .env.example .env

# Edit .env isi nilai asli
nano .env
```

### 2. Edit `.env`

```bash
# WAHA
WAHA_API_KEY=your_32_char_api_key
WAHA_DASHBOARD_PASSWORD=your_32_char_password

# n8n
N8N_HOST=YOUR_VPS_IP
WEBHOOK_URL=http://YOUR_VPS_IP:5678/
```

### 3. Deploy

```bash
# Jalankan semua container
docker compose up -d

# Cek status
docker compose ps
```

### 4. Setup n8n

1. Buka `http://YOUR_VPS_IP:5678`
2. Buat akun owner (email + password)
3. Import workflow dari `n8n-workflow.json`:
   - Klik area kosong di canvas
   - `Ctrl+V` (tempel JSON dari file)
4. Aktifkan workflow (toggle Active)

### 5. Setup WAHA

1. Buka `http://YOUR_VPS_IP:3001/dashboard/`
2. Login: `admin` / password dari `.env`
3. Buka session `default`
4. Scan QR code dari WhatsApp → Linked Devices
5. Set webhook via API:

```bash
curl -X PUT "http://localhost:3001/api/sessions/default" \
  -H "X-Api-Key: YOUR_WAHA_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "config": {
      "webhooks": [{
        "url": "http://n8n:5678/webhook/whatsapp-incoming",
        "events": ["message"],
        "retries": {"policy": "constant", "delaySeconds": 2, "attempts": 3}
      }]
    }
  }'
```

### 6. Test

Kirim pesan dari **HP lain** ke nomor WAHA:

| Pesan | Response |
|-------|----------|
| `halo` | "Halo! Ada yang bisa saya bantu?" |
| `jam berapa` | Jam sekarang (WIB) |
| `terima kasih` | "Sama-sama!" |
| `apa itu Bitcoin?` | AI jawaban dari 9router |

## 📁 File Structure

```
waha-n8n-bot/
├── docker-compose.yml      # WAHA + n8n containers
├── .env.example            # Template environment
├── .env                    # Your actual env (gitignored)
├── n8n-workflow.json       # n8n workflow (import langsung)
├── setup.sh                # One-click setup script
├── scripts/
│   ├── set-webhook.sh      # Set WAHA webhook
│   ├── test-send.sh        # Test kirim pesan
│   └── get-qr.sh           # Get QR code image
└── README.md
```

## 🔧 Management Commands

```bash
# Status
docker compose ps

# Logs
docker compose logs -f waha
docker compose logs -f n8n

# Restart
docker compose restart

# Stop
docker compose down

# Update
docker compose pull && docker compose up -d
```

## ⚙️ Configuration

### Engine Options

| Engine | CPU Usage | Memory | Notes |
|--------|-----------|--------|-------|
| `WEBJS` | 🔴 High (Chromium) | ~628MB | Default, full feature |
| `NOWEB` | 🟢 Low (~0%) | ~464MB | ✅ Recommended |
| `GOWS` | 🟡 Medium | ~300MB | Alternative |

### API Keys

- **WAHA API Key:** Untuk akses WAHA API (`X-Api-Key` header)
- **9router API Key:** Untuk AI chatbot (model `freetier`)
- **n8n API Key:** Untuk akses n8n API (otomatis dari dashboard)

## 🔒 Security Notes

- Jangan commit `.env` ke Git (sudah di-gitignore)
- Ganti semua API key & password sebelum deploy
- Gunakan firewall untuk batasi akses port
- Pertimbangkan reverse proxy (nginx) untuk HTTPS

## 🐛 Troubleshooting

### CPU 100% saat pesan masuk
→ Pastikan engine `NOWEB` di `.env`, bukan `WEBJS`

### Bot gak reply
1. Cek WAHA session status: `WORKING`
2. Cek webhook configured: `GET /api/sessions`
3. Cek n8n workflow active
4. Cek 9router API reachable: `curl http://localhost:20128/v1/models`

### QR Code expired
→ Re-scan dari WAHA dashboard atau jalankan `scripts/get-qr.sh`

## 📄 License

MIT

## 🙏 Credits

- [WAHA](https://waha.devlike.pro/) - WhatsApp HTTP API by devlike.pro
- [n8n](https://n8n.io/) - Workflow automation
- [9router](https://github.com/) - AI API router
