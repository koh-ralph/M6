# OpenClaw Installation Guide — Sources & Reference

Captured: 2026-04-29. Verified live against the official docs at the time of writing. Re-check before any major install decision; OpenClaw publishes dated releases (e.g. `2026.2.26`) and docs change.

Use this file as the canonical reference for a self-hosted NAS deployment of WingMan. There's also a Codespaces tutorial floating around — that approach is *not* recommended for production; see "Why not Codespaces" below for the reasoning.

---

## Primary sources (official)

| Source | URL | What it covers |
|---|---|---|
| OpenClaw home | https://openclaw.ai/ | Overview; quick-start one-liner; npm/git/source install paths; macOS companion app |
| Install index | https://docs.openclaw.ai/install | Full list of supported install methods (installer script, npm/pnpm/bun, source, Docker, Podman, Nix, Ansible, VPS, Docker VM runtime, Kubernetes, Fly.io, Hetzner, GCP, Azure, Railway, Render, Northflank) |
| **Docker install** | **https://docs.openclaw.ai/install/docker** | **Recommended path for the UGREEN NAS.** Image registry, tags, setup script, volumes, gateway port, onboarding flow |
| Docker VM runtime | https://docs.openclaw.ai/install/docker-vm-runtime | Sandboxed plugin runtime; relevant if scrapers run inside Docker-in-Docker |
| Kubernetes | https://docs.openclaw.ai/install/kubernetes | Only relevant if migrating off NAS to a cluster later |
| Hetzner | https://docs.openclaw.ai/install/hetzner | VPS reference; useful as a fallback if NAS hardware fails |
| Updating | https://docs.openclaw.ai/install/updating | Upgrade procedure; how to bump dated tags safely |
| Setup | https://docs.openclaw.ai/start/setup | Onboarding flow, gateway token, settings UI |
| Getting started | https://docs.openclaw.ai/start/getting-started | First-run flow |
| FAQ | https://docs.openclaw.ai/help/faq | Common issues |
| GitHub repo | https://github.com/openclaw/openclaw | Source, `scripts/docker/setup.sh`, issues |

---

## Recommended path for this project (UGREEN NASync DXP4800 Plus)

Per https://docs.openclaw.ai/install/docker:

1. **Image:** `ghcr.io/openclaw/openclaw:<tag>` from GitHub Container Registry.
   - Available tags: `main`, `latest`, dated (e.g. `2026.2.26`).
   - **Pin a dated tag** in production. Bump deliberately after reading release notes.
2. **Setup:** clone the OpenClaw repo on the NAS, then:
   ```bash
   export OPENCLAW_IMAGE="ghcr.io/openclaw/openclaw:2026.2.26"
   ./scripts/docker/setup.sh
   ```
   The script runs onboarding, generates a gateway token into `.env`, and starts compose.
3. **Volumes (all three required):**
   - `${HOME}/.openclaw` → config (`openclaw.json`), agent auth profiles, `.env` with gateway token
   - `${HOME}/.openclaw/workspace` → workspace data
   - Named volume `openclaw-plugin-runtime-deps` mounted at `/var/lib/openclaw/plugin-runtime-deps`
4. **Gateway:** port **18789**, web UI at `http://127.0.0.1:18789/`. **Bind to LAN / Tailscale only** — never publish to the internet.
5. **Healthchecks:** `/healthz` (liveness), `/readyz` (readiness). Wire `/readyz` into compose `healthcheck:` so the container restarts on hang, not just on crash.
6. **Telegram channel** — add via CLI, not interactive onboarding:
   ```bash
   docker compose run --rm openclaw-cli channels add --channel telegram --token "<botfather-token>"
   ```
7. **Lockdown:** PDF Part 5 still applies. Place `telegram-default-allowFrom.json` in the mounted `${HOME}/.openclaw/credentials/` directory containing only the owner's Telegram user ID.
8. **NAS layout suggestion:** `/volume1/docker/openclaw/` holds the cloned repo + compose; bind-mount `${HOME}/.openclaw` to a NAS share so onboarding survives container rebuilds. Set `restart: unless-stopped`.

---

## Why not Codespaces (the PDF's path)

- Codespaces auto-suspends after idle inactivity; the bot would go offline between customer messages.
- Free hours are capped monthly; a 24/7 bot blows the quota.
- State is tied to a deletable Codespace — re-onboarding required after each rebuild.
- Codespaces is not listed as a deployment method on https://docs.openclaw.ai/install. It's a tutorial host, not a production host.

The PDF's Parts 1, 4 (Telegram-side bits), 5 (allowFrom), and 6 (start + pairing flow) carry over to the Docker install. Parts 2 and 4a (Codespaces UI) do not.

---

## Why not the bare `curl install.sh | bash` inside an Ubuntu container

- Builds a snowflake image; no version pinning; harder to upgrade reproducibly.
- Misses the official volume layout and the plugin-runtime-deps named volume.
- No health endpoints baked in; harder to wire into UGOS Container Manager auto-restart.
- The official `ghcr.io/openclaw/openclaw` image already does this correctly.

Use `curl install.sh | bash` only for laptop/dev experimentation, not for the NAS bot.

---

## Re-verify before each major change

When upgrading or re-installing, re-fetch:
- https://docs.openclaw.ai/install/docker — tags, volumes, port, env vars
- https://docs.openclaw.ai/install/updating — upgrade steps
- https://github.com/openclaw/openclaw/releases — release notes for the dated tag you plan to pin

Update this file (and the `openclaw-nas-bot` skill) if any of those change.
