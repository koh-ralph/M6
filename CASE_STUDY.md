# Case Study — "DM Works, Group Silent"

How I spent ~8 hours debugging a Telegram bot that replied in DM but ignored the family group, and the one-line config fix that turned out to solve it.

This document is a polished version of the live debugging session. It's intentionally written so the next engineer who hits this same symptom can find the fix in two minutes instead of a day.

---

## TL;DR (for the next person)

**Symptom:** OpenClaw's Telegram bot replies in 1:1 DM but never replies in a group, even though the bot is admin, BotFather Privacy Mode is disabled, the user @-mentions the bot, and `requireMention: false` is set on the group.

**Fix:** Add this top-level block to your `openclaw.json`:

```json
"messages": {
  "groupChat": {
    "visibleReplies": "automatic"
  }
}
```

Restart the gateway. Group replies work immediately.

**Why:** OpenClaw deliberately suppresses the agent's final reply in groups to prevent spam. The `visibleReplies: "automatic"` flag is the opt-in. As of OpenClaw 2026.4.27 this is not in the public docs, but the maintainer confirmed it on the GitHub issue thread.

---

## The setup

- OpenClaw 2026.4.27 in Docker on a UGREEN NASync DXP4800 Plus running UGOS Pro
- Telegram bot (display name "WingMan")
- Personal family supergroup, bot is admin with "Send Messages" permission
- Privacy Mode disabled in BotFather
- Google Gemini 2.5 Flash Lite as the agent's LLM provider

In a 1:1 DM, the bot worked end-to-end: agent ran, reply came back. In the group, the bot received the message (👀 reaction sometimes, "typing…" indicator), the agent ran (visible in logs), but no reply ever reached the group.

---

## What I tried (and why each failed)

### 1. BotFather Privacy Mode

The default for new bots. With Privacy Mode ON, the bot only sees commands and direct mentions. **Already disabled** in BotFather. Verified in `@BotFather → /mybots → <YourBot> → Bot Settings → Group Privacy → "Privacy mode is disabled"`.

After toggling, removed and re-added the bot to the group (the toggle only takes effect on re-add). Still no reply.

### 2. Bot admin permissions

Telegram requires bots to have explicit "Send Messages" permission. **Already admin** with that permission set. Verified by direct curl:

```bash
curl -X POST "https://api.telegram.org/bot<TOKEN>/sendMessage" \
  -d "chat_id=-100XXXXXXXXX" -d "text=test"
```

Returned `HTTP 200` with the message landing in the group. So token, group ID, and admin permission were all correct.

### 3. Supergroup migration

The group was originally created as a regular group, then auto-upgraded by Telegram to a supergroup. The chat ID changed from `-XXX...` to `-100XXXXX...`. Curl to the old ID returned:

```json
{
  "ok": false,
  "error_code": 400,
  "description": "Bad Request: group chat was upgraded to a supergroup chat",
  "parameters": { "migrate_to_chat_id": -100XXXXXXXXX }
}
```

Updated every reference in `openclaw.json` to the new ID. Direct API still worked. OpenClaw still didn't reply.

### 4. Existing GitHub issues

Found three plausible upstream issues (`#28901`, `#29175`, `#32524`) that described similar symptoms after a 2026.2.x security update. The recommended fixes were:

- Top-level `channels.telegram.groupPolicy: "open"`
- Top-level `channels.telegram.groupAllowFrom: ["<user-id>"]`

Applied both. No change.

### 5. Pairing system (community article)

A blog post claimed OpenClaw has a separate pairing approval system for groups, accessed via:

```bash
openclaw pairing list --channel telegram
```

Output: `No pending telegram pairing requests.`

The CLI help text revealed: *"Secure DM pairing — approve inbound DM pairing requests."* Pairing is **DM-only**. The article was wrong about it applying to groups.

### 6. Network / IPv6 hang

The gateway logs showed earlier:
```
[telegram] fetch fallback: enabling sticky IPv4-only dispatcher (codes=ENETUNREACH)
[telegram] sendChatAction failed: Network request for 'sendChatAction' failed!
```

Hypothesis: Docker's IPv6 bridge was blackholing some Telegram API calls. Applied `NODE_OPTIONS=--dns-result-order=ipv4first` to the gateway container.

This was real evidence, but turned out **not** to be the group-reply cause. The cron scripts (using plain curl, same network stack) sent group messages successfully. Outbound to groups was fine.

### 7. Gateway auth token mismatch

`channels status --probe` printed:
```
gateway closed (1008): unauthorized: gateway token mismatch
```

The internal CLI couldn't authenticate to the gateway HTTP API. Tempting hypothesis. But the official OpenClaw security docs make it clear:

> "`gateway.auth.token` controls WebSocket client authentication to the Gateway, **not message routing or channel sends.**"

> "Telegram bot tokens, for example, are configured separately under `channels.telegram.tokenFile`."

So a gateway-token mismatch could not be blocking Telegram outbound. Cosmetic.

---

## Filing the issue

After all the above, I filed [openclaw#75494](https://github.com/openclaw/openclaw/issues/75494) with:

- The full setup
- All the fixes I had already applied
- Verbatim probe output (`groups:unmentioned, works, audit ok`)
- Network proof (curl works, agent runs, only the final reply is missing)
- Direct quotes from the related issue threads I had referenced

---

## The maintainer's reply

Within an hour, `@clawsweeper` (a maintainer-bot/triage account) replied:

> "Current main shows `groups:unmentioned` is emitted when any configured Telegram group has `requireMention: false`, and group/channel turns intentionally suppress normal final replies by default unless the agent uses the message tool or `messages.groupChat.visibleReplies` is set to `automatic`."

The issue was closed as "Not planned" — i.e. *configuration, not a bug*.

The fix was a single config flag I had never seen referenced anywhere.

---

## The actual fix

```bash
# On the NAS
python3 -c "import json; p='/path/to/openclaw.json'; cfg=json.load(open(p)); cfg.setdefault('messages',{}).setdefault('groupChat',{})['visibleReplies']='automatic'; json.dump(cfg, open(p,'w'), indent=2); print('done')"
docker compose restart openclaw-gateway
```

After restart, the bot replied in the group on the very first @-mention.

---

## What I learned

1. **`groups:unmentioned` was a red herring.** It's a *state flag* (group has `requireMention: false`), not a drop reason. If the next person sees this in their probe output, they should ignore it and look elsewhere.

2. **By default, OpenClaw silences group replies.** This is a defensible product decision (don't spam family chats with agent output), but the opt-in flag is essential and undocumented.

3. **DM working in parallel was misleading.** It made me focus on group-specific routing for hours. In hindsight, the right next step would have been: *"the agent can speak in DM and through the cron scripts; what governs whether its OWN final reply is delivered to a given chat type?"*

4. **File the issue earlier.** The maintainer's one-paragraph reply was worth more than every blog post and Discord thread combined. Don't be shy about asking upstream — that's what issue trackers are for.

5. **Workarounds are still worth building.** While waiting on the upstream answer, I built a separate cron + curl pipeline for scheduled posts. It runs in parallel and doesn't depend on OpenClaw at all. That defense-in-depth means the family still gets daily prayers and birthday greetings even if OpenClaw breaks again later.

---

## For the next engineer

If you land here Googling **"OpenClaw bot doesn't reply in Telegram group"** or **"groups:unmentioned"** or **"telegram supergroup silent OpenClaw"**:

1. Set `messages.groupChat.visibleReplies` to `"automatic"` in `openclaw.json`.
2. Restart the gateway.
3. Try again.

That's it. You can stop debugging now.
