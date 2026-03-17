#!/usr/bin/env bash
set -euo pipefail

echo ""
echo "  🦞 OpenClaw Docker Setup"
echo "  ========================"
echo ""

# Check docker
if ! docker info &>/dev/null 2>&1; then
  echo "❌ Docker is not running. Start Docker first."
  exit 1
fi

# Pull image
echo "⬇️  Pulling OpenClaw image..."
docker pull ghcr.io/openclaw/openclaw:latest

# Ensure required API key is available for containerized onboarding.
if [[ ! -f .env ]] || ! grep -q '^GEMINI_API_KEY=' .env; then
  echo "❌ Missing GEMINI_API_KEY in .env"
  echo "   Add this line to .env: GEMINI_API_KEY=your_key_here"
  exit 1
fi

# Ensure Telegram bot token is available for OpenClaw runtime.
if [[ ! -f .env ]] || ! grep -q '^TG_BOT=' .env; then
  echo "❌ Missing TG_BOT in .env"
  echo "   Add this line to .env: TG_BOT=your_telegram_bot_token"
  exit 1
fi

# Ensure gateway pairing token is available and not hardcoded in compose.
if [[ ! -f .env ]] || ! grep -q '^OPENCLAW_GATEWAY_TOKEN=' .env; then
  echo "❌ Missing OPENCLAW_GATEWAY_TOKEN in .env"
  echo "   Add this line to .env: OPENCLAW_GATEWAY_TOKEN=your_long_random_token"
  exit 1
fi

# Fix ownership in named volumes from any prior root-created files.
echo "🛠️  Fixing OpenClaw volume permissions..."
docker compose run --rm --entrypoint sh --user root openclaw-cli -lc \
  'mkdir -p /home/node/.openclaw /home/node/.openclaw/workspace && chown -R node:node /home/node/.openclaw'

# Run onboarding via the CLI service (correct entrypoint)
echo ""
echo "🔧 Starting setup wizard..."
echo "   → Pick your AI provider and paste your API key"
echo "   → Choose Telegram as the channel"
echo "   → Paste your bot token from @BotFather"
echo ""
docker compose run --rm openclaw-cli onboard

# Start gateway
echo ""
echo "🚀 Starting gateway..."
docker compose up -d openclaw

