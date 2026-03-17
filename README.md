# OpenClaw Docker Command Reference

> All `docker exec` commands assume your container is named `openclaw`.
> If you get "unauthorized" errors, add `-e OPENCLAW_GATEWAY_TOKEN=<your_token>` after `-it`.

---

## Gateway management

| Command | What it does |
|---------|-------------|
| `docker exec -it openclaw openclaw status` | Show gateway status, model, channels |
| `docker exec -it openclaw openclaw gateway status` | Gateway process health check |
| `docker compose restart` | Restart gateway (after config changes) |
| `docker compose logs -f` | Watch live gateway logs |
| `docker exec -it openclaw openclaw doctor` | Auto-diagnose config issues |
| `docker exec -it openclaw openclaw doctor --fix` | Auto-fix detected config problems |
| `docker exec -it openclaw openclaw health` | Full health snapshot |
| `docker compose pull && docker compose up -d` | Update to latest version |
| `docker exec -it openclaw openclaw backup create` | Backup all config + memory |

---

## Authentication + device pairing

| Command | What it does |
|---------|-------------|
| `docker exec -it openclaw openclaw dashboard --no-open` | Print dashboard URL with token |
| `docker exec -it openclaw openclaw devices list` | List pending device pairing requests |
| `docker exec -it openclaw openclaw devices approve <ID>` | Approve a device (browser, app) |
| `docker exec -it openclaw openclaw config get gateway.auth.token` | Print current gateway token |
| `docker exec -it openclaw openclaw doctor --generate-gateway-token` | Generate a new gateway token |

---

## Model management

| Command | What it does |
|---------|-------------|
| `docker exec -it openclaw openclaw models list` | List all configured models |
| `docker exec -it openclaw openclaw models set <model>` | Switch primary model |
| `docker exec -it openclaw openclaw config get models` | Show full model config |
| `docker exec -it openclaw openclaw config set models.failover '["model1","model2"]'` | Set failover chain |

**Common model strings:**

- `google/gemini-2.5-flash` — fast, cheap
- `google/gemini-2.5-pro` — smarter, still affordable
- `anthropic/claude-sonnet-4-20250514` — strong all-rounder
- `anthropic/claude-opus-4-6` — most capable
- `openai/gpt-4o` — OpenAI flagship

---

## Configuration

| Command | What it does |
|---------|-------------|
| `docker exec -it openclaw openclaw config get <key>` | Read a config value |
| `docker exec -it openclaw openclaw config set <key> <value>` | Set a config value |
| `docker exec -it openclaw openclaw configure` | Interactive config editor |
| `docker exec -it openclaw cat /home/node/.openclaw/openclaw.json` | Print full raw config |

---

## Channels + Telegram

| Command | What it does |
|---------|-------------|
| `docker exec -it openclaw openclaw pairing list telegram` | Show pending Telegram pairing codes |
| `docker exec -it openclaw openclaw pairing approve telegram <CODE>` | Approve a Telegram user |
| `docker exec -it openclaw openclaw config set channels.telegram.groupPolicy '"open"'` | Allow all group messages |
| `docker exec -it openclaw openclaw config set channels.telegram.allowFrom '["ID1","ID2"]'` | Whitelist Telegram user IDs |
| `docker exec -it openclaw openclaw config set channels.telegram.groupAllowFrom '["ID1"]'` | Whitelist group senders |
| `docker exec -it openclaw openclaw channels add --channel discord --token <token>` | Add a new channel |

---

## Skills + tools

| Command | What it does |
|---------|-------------|
| `docker exec -it openclaw openclaw skills list` | List all loaded skills |
| `docker exec -it openclaw npx clawhub install <name>` | Install a skill from ClawHub |
| `docker exec -it openclaw npx clawhub update --all` | Update all installed skills |
| `docker exec -it openclaw openclaw config set tools.profile '"full"'` | Enable all tools (file, exec, browser) |
| `docker exec -it openclaw openclaw config set tools.profile '"messaging"'` | Chat-only mode (no file/exec) |
| `docker exec -it openclaw openclaw config set tools.exec.approval '"always"'` | Require approval before running commands |

---

## Sessions + memory

| Command | What it does |
|---------|-------------|
| `docker exec -it openclaw openclaw sessions list` | List active sessions |
| `docker exec -it openclaw openclaw memory list` | Show stored memories |
| `docker exec -it openclaw openclaw memory search <query>` | Search memory |
| `docker exec -it openclaw openclaw reset` | Reset current session |
| `docker exec -it openclaw openclaw logs` | View agent logs |
| `docker exec -it openclaw openclaw logs --follow` | Tail agent logs live |

---

## Telegram in-chat slash commands

Send these directly to your bot in Telegram:

| Command | What it does |
|---------|-------------|
| `/status` | Session status — model, tokens used, cost |
| `/model <name>` | Switch model for this session |
| `/reset` | Reset conversation / start fresh |
| `/compact` | Compress conversation to save tokens |
| `/tts on` | Enable text-to-speech voice notes |
| `/tts off` | Disable text-to-speech |
| `/web on` | Enable web search |
| `/web off` | Disable web search |

---

## Quick fixes

**Dashboard shows "pairing required":**
```bash
docker exec -it openclaw openclaw dashboard --no-open
# Copy the full URL it prints into your browser
# If still stuck:
docker exec -it openclaw openclaw devices list
docker exec -it openclaw openclaw devices approve <REQUEST_ID>
```

**Gemini rate limit error:**
```bash
# Switch to a different model
docker exec -it openclaw openclaw models set google/gemini-2.5-flash
```

**Bot not responding in group chat:**
```bash
# Make group policy open
docker exec -it openclaw openclaw config set channels.telegram.groupPolicy '"open"'
docker compose restart
```

**Let a friend use the bot:**
```bash
# Friend messages @userinfobot on Telegram to get their numeric ID
docker exec -it openclaw openclaw config set channels.telegram.allowFrom '["YOUR_ID","FRIEND_ID"]'
# Friend messages the bot → gets pairing code → you approve it
docker exec -it openclaw openclaw pairing approve telegram <CODE>
```

**Nuclear reset (start over):**
```bash
docker compose down
docker volume rm openclaw_openclaw-config openclaw_openclaw-workspace
# Then re-run setup.sh
```