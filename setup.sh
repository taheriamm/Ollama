#!/bin/bash

set -e

echo "✅ شروع نصب Ollama + WebUI..."

# بررسی نصب بودن Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker نصب نیست. لطفاً ابتدا Docker را نصب کنید."
    exit 1
fi

# بررسی نصب بودن Docker Compose
if ! command -v docker compose &> /dev/null; then
    echo "❌ Docker Compose نصب نیست. اگر از Docker Desktop یا نسخه‌های جدید Docker استفاده می‌کنید، باید command 'docker compose' کار کند."
    exit 1
fi

# ساخت دایرکتوری پروژه
mkdir -p ollama-webui
cd ollama-webui

# ساخت فایل docker-compose.yml
cat <<EOF > docker-compose.yml
version: '3.8'

services:
  ollama:
    image: ollama/ollama
    container_name: ollama
    ports:
      - "11434:11434"
    volumes:
      - ollama_data:/root/.ollama
    restart: always

  webui:
    image: ghcr.io/open-webui/open-webui:main
    container_name: open-webui
    depends_on:
      - ollama
    ports:
      - "3000:3000"
    environment:
      - OLLAMA_BASE_URL=http://ollama:11434
    volumes:
      - webui_data:/app/backend/data
    restart: always
    networks:
      - ollama-net

volumes:
  ollama_data:
  webui_data:

networks:
  ollama-net:
    driver: bridge
EOF

# اجرای سرویس‌ها
echo "🚀 اجرای Docker Compose..."
docker compose up -d

echo "✅ همه چیز با موفقیت بالا آمد!"

# نمایش آی‌پی و پورت
SERVER_IP=$(hostname -I | awk '{print $1}')
echo ""
echo "🌐 حالا می‌تونی با مرورگر بری به:"
echo "👉 http://$SERVER_IP:3000"
echo ""
echo "🧠 برای اجرای یک مدل مثلاً mistral اینو بزن:"
echo "    docker exec -it ollama ollama run mistral"
