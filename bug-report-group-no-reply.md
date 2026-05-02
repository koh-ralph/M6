> **STATUS: RESOLVED (2026-05-01)**
>
> Filed as GitHub issue [#75494](https://github.com/openclaw/openclaw/issues/75494). Maintainer closed it as "Not planned, configuration/support, not a bug." The fix is one undocumented config key:
>
> ```json
> "messages": {
>   "groupChat": {
>     "visibleReplies": "automatic"
>   }
> }
> ```
>
> Add to `openclaw.json` (top-level, sibling of `channels`/`agents`/`gateway`), then `docker compose restart openclaw-gateway`. Group replies start working immediately.
>
> Maintainer's exact wording: *"group/channel turns intentionally suppress normal final replies by default unless the agent uses the message tool or `messages.groupChat.visibleReplies` is set to `automatic`."*
>
> The `groups:unmentioned` flag in `channels status --probe` was a red herring — it's just emitted when a group has `requireMention: false`, not a drop reason.
>
> ---
>
> Original report below for reference.

Hey, hoping someone's seen this one before. I've been on it for hours and I've run out of ideas.

I'm running OpenClaw 2026.4.27 on a UGREEN NAS (Docker on UGOS Pro). The Telegram bot @XXXXX works beautifully in DM. I send a message, the agent runs, it replies. Easy.

The problem is in my group XXXXX (chat ID XXXXX). The bot is in there as an admin and it can clearly see the messages, because sometimes it reacts with 👀 and shows "typing…". But it never actually sends a reply. Total silence.

When I run `openclaw channels status --probe` it looks healthy: `enabled, configured, running, connected, mode:polling, works, audit ok`. Except for one weird flag right at the end: **`groups:unmentioned`**. And that's with `requireMention: false` set on the group. Earlier in the logs I also saw the agent's output going to `channel=webchat` instead of the Telegram lane, which feels like it might be related.

I know it isn't a network or auth issue, because if I curl `sendMessage` straight to that chat ID, the message lands fine in the group. So the bot token, the group ID, and the admin permissions are all correct. Something inside OpenClaw is just refusing to let group replies leave the building.

Here's everything I've already tried, so I don't waste your time:

Telegram side:
- Disabled Privacy Mode in BotFather (checked twice)
- Confirmed "Groups are enabled" for the bot
- Kicked and re-added the bot after toggling privacy
- Made it an admin with Send Messages permission
- Verified direct `sendMessage` curl works (HTTP 200)

The group itself:
- It got upgraded from a regular group to a supergroup at some point. Old ID was XXXXX, new ID is XXXXX. I updated every config reference to the new one, and the direct API call works fine on it.

In `openclaw.json` I've set basically everything the GitHub issues and Discord threads suggested:
- Top-level `groupPolicy: "open"`
- Top-level `groupAllowFrom: ["XXXXX"]`
- Top-level `allowFrom: ["XXXXX"]`
- Per-group `enabled: true`, `groupPolicy: "open"`, `requireMention: false`, `allowFrom: ["XXXXX"]`
- `dmPolicy: "allowlist"`
- Turned on `diagnostics.flags: ["telegram.*"]` for verbose logs
- Removed the Cerebras fallback (it was sticky), running Google Gemini only

CLI commands I ran:
- `openclaw doctor --fix`, found nothing to fix
- `openclaw security audit`, passed
- `openclaw pairing list --channel telegram`, no pending requests
- `openclaw channels list`, channel shows configured and enabled

Wiped stuff:
- All session JSONLs in `agents/main/sessions/` (a few times)
- `auth-profiles.json` and `models.json`
- Reinstalled the gateway image
- Restarted the container many, many times

Network is fine. The container reaches `api.telegram.org` and gets HTTP 302 back. I had some `ENETUNREACH` warnings earlier today, but those went away after a restart.

And just to be thorough, I tested the bot every way I could think of:
- `@XXXXX hello` with the mention: no reply
- `hello bot please respond` plain text, no mention: no reply
- Tested from my own account and from another group member: both go nowhere

So has anyone seen `groups:unmentioned` showing up despite `requireMention: false`? Is there a hidden config flag I'm missing, or is this an actual bug in 2026.4.27? I saw similar reports in #28901, #29175 and #32524, but the fixes from those are already applied in my config.

Any pointers would be massively appreciated. Happy to share the full sanitised config or gateway logs if it helps narrow it down.

Thanks 🙏
