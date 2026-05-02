# Setup Guide

End-to-end deployment instructions for forking this repo and running your own family/relationship bot. Estimated time: 60–90 minutes.

---

## What you need

- A computer that's always on, ideally a NAS or small Linux box. Tested on UGREEN NASync DXP4800 Plus running UGOS Pro (Debian-based)
- Docker and Docker Compose v2 installed
- Telegram account
- Google account (for free Gemini Flash Lite API)
- Optional: Tailscale for remote SSH access

---

## Step 1 — Clone the repo

```bash
git clone https://github.com/<YOUR_USERNAME>/<YOUR_REPO>.git
cd <YOUR_REPO>
```

Or download the ZIP from GitHub and extract.

---

## Step 2 — Create the Telegram bot

1. In Telegram, open `@BotFather`
2. Send `/newbot`
3. Follow the prompts to choose a display name and username
4. **Save the bot token** somewhere secure. Format: `1234567890:AAxx...`. Treat it like a password.
5. In `@BotFather`, run `/mybots → <your bot> → Bot Settings → Group Privacy → Disable`
6. (Optional) `/mybots → <your bot> → Allow Groups → Enabled`
7. Add the bot to your family group, promote to admin with "Send Messages" permission

---

## Step 3 — Get a Google Gemini API key

1. Visit https://aistudio.google.com/app/apikey
2. Click "Create API key", select your Google Cloud project
3. **Save the key** (format `AIzaSy...`)
4. (Recommended) Enable billing on the Google project for the paid tier — Flash Lite is cheap (cents per month for this workload)

---

## Step 4 — Find your group's chat ID

1. Send any message in the group from your own Telegram account
2. In a browser, visit:
   ```
   https://api.telegram.org/bot<YOUR_BOT_TOKEN>/getUpdates
   ```
3. Look for the latest entry. The chat ID is in `chat.id`. Supergroups look like `-1001234567890` (negative number with `-100` prefix).

---

## Step 5 — Install OpenClaw

Follow [installation_guide.md](installation_guide.md) for the canonical OpenClaw Docker install. Quick summary:

```bash
mkdir -p /volume1/docker/openclaw/{repo,home}
cd /volume1/docker/openclaw/repo
# Download OpenClaw's docker-compose.yml per their official install docs
# Mount /volume1/docker/openclaw/home as the OpenClaw config volume
docker compose up -d
```

---

## Step 6 — Configure OpenClaw

Edit `/volume1/docker/openclaw/home/.openclaw/openclaw.json` and add at minimum:

```json
{
  "channels": {
    "telegram": {
      "enabled": true,
      "botToken": "<YOUR_BOT_TOKEN>",
      "dmPolicy": "allowlist",
      "allowFrom": ["<YOUR_TELEGRAM_NUMERIC_USER_ID>"],
      "groupPolicy": "open",
      "groupAllowFrom": ["<YOUR_TELEGRAM_NUMERIC_USER_ID>"],
      "groups": {
        "<YOUR_GROUP_CHAT_ID>": {
          "enabled": true,
          "groupPolicy": "open",
          "requireMention": false,
          "allowFrom": ["<YOUR_TELEGRAM_NUMERIC_USER_ID>"]
        }
      }
    }
  },
  "messages": {
    "groupChat": {
      "visibleReplies": "automatic"
    }
  },
  "models": {
    "providers": {
      "google": {
        "apiKey": "<YOUR_GEMINI_API_KEY>",
        "models": [
          { "id": "gemini-2.5-flash-lite", "name": "Gemini 2.5 Flash-Lite" }
        ]
      }
    }
  }
}
```

> **CRITICAL:** The `messages.groupChat.visibleReplies: "automatic"` block is the fix for the well-known "DM works, group silent" symptom. See [CASE_STUDY.md](CASE_STUDY.md) for the full story. Without this flag, the bot will receive and process group messages but never deliver a visible reply.

Then `chmod 600 /volume1/docker/openclaw/home/.openclaw/openclaw.json` so only you can read it.

Restart the gateway:
```bash
docker compose restart openclaw-gateway
```

Test by sending the bot a DM. Then test in your group with `@<your-bot> hello`.

---

## Step 7 — Set up the cron-driven scheduled posts

```bash
# Copy the cron folder onto the NAS
mkdir -p /volume1/docker/openclaw/cron
cp -r cron/* /volume1/docker/openclaw/cron/

# Create the secrets file (chmod 600)
cp /volume1/docker/openclaw/cron/secrets.env.example /volume1/docker/openclaw/cron/secrets.env
nano /volume1/docker/openclaw/cron/secrets.env
chmod 600 /volume1/docker/openclaw/cron/secrets.env

# Make all scripts executable
chmod 700 /volume1/docker/openclaw/cron/*.sh
```

Edit the per-script values for your situation:
- `monthiversary.sh` — set `START_YEAR` and `START_MONTH` to the start of your relationship
- `anniversary.sh` — same
- `birthday_partner.sh` — set `PARTNER_NAME` in your `secrets.env` and pick the cron date for their birthday
- `birthday_self.sh` — set `SELF_NAME` in your `secrets.env` and pick the cron date for your birthday

Install the cron schedules:

```bash
sudo crontab -e
```

Paste the seven cron lines from [cron/README.md](cron/README.md), adjust dates if your birthdays/anniversary differ.

Verify timezone:
```bash
date
sudo timedatectl set-timezone Asia/Singapore  # adjust for your region
```

Test one script manually:
```bash
/volume1/docker/openclaw/cron/daily_prayer.sh
```

A message should land in your group within 10 seconds.

---

---

## Step 9 — Lock it down

Run OpenClaw's security audit:

```bash
docker compose exec -T openclaw-gateway node dist/index.js security audit
```

Address any CRITICAL findings. WARN findings can be reviewed and accepted with documented reasons.

Recommended hardening (already in the example config above):
- `gateway.controlUi.allowInsecureAuth: false`
- `gateway.auth.rateLimit` set
- `tools.fs.workspaceOnly: true`
- `tools.sessions.visibility: "agent"`
- Config file `chmod 600`

---

## Step 10 — Ongoing maintenance

| When | What |
|---|---|
| Bot token leaks anywhere | Revoke in BotFather, regenerate, update `botToken` in `openclaw.json` AND `secrets.env`, restart |
| Gemini key leaks | Delete in AI Studio, generate new, update both files, restart |
| Telegram migrates a group to a supergroup | Update the chat ID in `openclaw.json` AND `secrets.env` |
| OpenClaw releases a major version | Read the changelog before upgrading; some configs (especially `groupPolicy`, `messages.groupChat.*`) may have shifted |

---

## Tuning who and when the bot responds

Inside a group, the **`requireMention`** flag controls whether the bot listens to every message or only when explicitly addressed:

```json
"groups": {
  "<YOUR_GROUP_CHAT_ID>": {
    "requireMention": true
  }
}
```

| Value | Effect inside that group |
|---|---|
| `true` | Bot stays silent unless someone @mentions it, replies to one of its messages, or uses a slash command. **Recommended for shared family chats** so casual conversation isn't interpreted as commands. |
| `false` | Bot reads and processes every message. Useful for **dedicated bot channels** where every message is meant for the bot. |

This setting is **per-group**. It does NOT affect DM with the bot — in DM, every message is addressed to the bot by definition and there is no concept of mention.

To change the value, edit `openclaw.json` on the NAS and restart the gateway:

```bash
python3 -c "import json; p='/path/to/openclaw.json'; cfg=json.load(open(p)); cfg['channels']['telegram']['groups']['<GROUP_ID>']['requireMention']=True; json.dump(cfg, open(p,'w'), indent=2)"
docker compose restart openclaw-gateway
```

### Adding more allowed users

By default the bot only responds to the user IDs in `allowFrom`. To let another family member invoke the bot, add their numeric Telegram user ID to:

- top-level `channels.telegram.allowFrom` (DM access)
- top-level `channels.telegram.groupAllowFrom` (group access globally)
- per-group `groups.<id>.allowFrom` (group-specific)

The user can find their numeric Telegram ID by messaging `@userinfobot` and reading the reply.

---

## Troubleshooting

| Symptom | First thing to check |
|---|---|
| Bot doesn't reply in DM | `docker compose logs openclaw-gateway` and look for `getMe returned 401` (= bad token) |
| Bot doesn't reply in group, but DM works | Did you set `messages.groupChat.visibleReplies: "automatic"` in `openclaw.json`? See [CASE_STUDY.md](CASE_STUDY.md) |
| Cron script doesn't fire | `sudo crontab -l` to verify schedule, and check `/volume1/docker/openclaw/cron/_cron.log` for errors |
| Gemini call fails | Check the API key is valid and billing is enabled at https://aistudio.google.com/app/apikey |
| Bot is stuck in tool-use loop | Wipe sessions: `rm /volume1/docker/openclaw/home/.openclaw/agents/main/sessions/*.jsonl` and restart |

For deeper triage, [CASE_STUDY.md](CASE_STUDY.md) walks through the most painful debugging path I went through, with hypotheses + outcomes for each.
