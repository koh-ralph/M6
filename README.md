# WingMan

> **Your Personal Assistant — Right Inside Your Telegram. Built for you in 48 hours.**

WingMan reminds the kids about homework. Tracks every important date. Suggests Wednesday's date-night plan. So you never forget another task — at home or at work — again.

Lives on your own computer or our cloud. No subscription. No data leaks. No new app to learn. Just an AI that handles the boring half of your day from the chat you already check 100× a day.

🔗 **Live page:** [artificialintelligence.sg/wingman](https://artificialintelligence.sg/wingman)
🔗 **Source:** [github.com/koh-ralph/M6](https://github.com/koh-ralph/M6)

> **Module 6 Capstone · NTU SCTP, Data Science & AI**

---

## You're not bad at managing tasks. You just don't have a system. WingMan is that system.

If any of this sounds familiar:

- You forgot the family anniversary again. The dentist appointment last week. The school PTA meeting on Tuesday. Reminder apps spam you, then get muted, then forgotten.
- You wasted 20 minutes Googling a kid-friendly restaurant near the office. ChatGPT answered, but it doesn't know your area, your budget, or what you tried last month.
- Your team answers the same 10 customer questions every day. The pricing PDF, the refund policy, the SOP — all sit on someone's laptop. Nobody can find anything fast.
- Your industry has its own tools, jargon, and APIs. Off-the-shelf bots don't speak your language. Building one from scratch needs an engineer you don't have.

The result? Tasks slip. Customers wait. Family forgets. **Your time evaporates.**

---

## Meet WingMan. One Bot. Multiple Engines. Infinitely Scalable.

WingMan is one Telegram identity backed by independent specialist engines. Three ship by default — **Scheduler**, **OpenClaw Agent**, and **RAG / Business API** — but the architecture is modular. Bolt on a fourth, fifth, or tenth engine as your needs grow. To your users it's still one personality. Behind the curtain, each engine is a focused expert.

```
                       Telegram (one bot identity)
                                 ▲
                                 │
                          ┌──────┴──────┐
                          │  ⚡ Router  │ picks the right specialist
                          └──────┬──────┘
                                 │
        ┌────────────┬───────────┼────────────┬────────────┐
        │            │           │            │            │
   ┌────┴────┐  ┌────┴────┐ ┌────┴────┐  ┌────┴────┐  ┌────┴────┐
   │ENGINE 1 │  │ENGINE 2 │ │ENGINE 3 │  │ENGINE 4 │  │ENGINE N │
   │⏰        │  │💬        │ │📚        │  │👁        │  │🔌        │
   │Scheduler│  │OpenClaw │ │RAG /    │  │Listener │  │Bring    │
   │         │  │Agent    │ │Business │  │+ Mod    │  │your own │
   │         │  │         │ │API      │  │         │  │         │
   │ ✅ Live │  │ ✅ Live │ │ ✅ Live │  │📋 Design│  │   ∞     │
   └─────────┘  └─────────┘ └─────────┘  └─────────┘  └─────────┘
```

### Engine 1 — ⏰ Scheduler. Daily rituals on autopilot.
Cron-driven. Posts the right message at the right time, every time. The reliable workhorse.
- Meet-up reminders ("Leave now for 6 PM dinner")
- Daily motivation quote at 8 AM
- Morning prayer / devotion at 7 AM
- Kids' homework + bedtime routine
- Anniversary, birthday, monthiversary
- Wednesday date-night nudge

### Engine 2 — 💬 OpenClaw Agent. Answers when you ask.
Open-ended conversation. Remembers yesterday, reasons today. Only replies when mentioned, never spam.
- "@WingMan where should we eat tonight?"
- "@WingMan what's the weather?"
- "@WingMan summarize today's news"
- "@WingMan draft a polite reply to this"
- "@WingMan plan our weekend"
- Group + DM, with full memory of both

### Engine 3 — 📚 RAG / Business API. Knows YOUR business.
Vector-indexed on your documents. Pulls live data from your APIs. Answers questions only your team or customers can ask.
- Customer FAQ from your pricing PDF
- "What's our refund policy?"
- Live order status from your CRM
- Inventory queries from your ERP
- Internal SOP / runbook lookup
- Community moderation + welcome flows

### Engine 4 — 👁 Listener / Moderator. Silent intelligence.
Observes group activity without responding to each message. Acts on patterns: spam, abuse, broken commitments, weekly summaries.

### Engine N — 🔌 Bring your own.
The same router can call a fourth engine for voice transcription, a fifth for image generation, a sixth for a private LLM, or any webhook you can describe in JSON. Built on the OpenClaw multi-agent kit, LangGraph state machines, and Telegram supergroup hand-offs. **You're not buying a bot, you're buying a platform.**

---

## Same WingMan bot. Three different chats. Three different brains.

Family. Community. Work. WingMan adapts to the room, with all three engines running side by side on the same identity.

### 👨‍👩‍👧 Family Chat
- *7:00 AM* — 💖 "Reminder for the family today: 'Love one another deeply, from the heart.' (1 Peter 4:8). One small kindness goal each. What's yours?" *(Engine 1)*
- *6:30 PM* — User: "@WingMan where should we go for dinner tonight?" → "🍜 Som Tam Lake just opened on East Coast (4.6★). Outdoor seating, kid-friendly, ~$12/pax. Want me to check availability for 7 PM?" *(Engine 2)*
- *8:00 PM* — User: "@WingMan help with Primary 4 fractions homework." → "📚 From the MOE syllabus: break each fraction into a number-line diagram first. Question 4 wants common denominators. LCM of 4 and 6 = 12, so 3/4 → 9/12 and 1/6 → 2/12. Add: 11/12." *(Engine 3)*

### 🏓 Community Chat
- *3:00 PM* — 🏓 "Tonight's pickleball: 7:00 PM at Bishan Sports Hall, Court 3. 6 players RSVP'd. Bring a spare ball and water!" *(Engine 1)*
- *4:14 PM* — User: "@WingMan which courts are free this Saturday morning?" → "🗓 Sat 8 AM available: Bukit Gombak Hall A (Courts 1, 2), Bishan B (Court 5). Toa Payoh fully booked. Reserve now?" *(Engine 2)*
- *4:17 PM* — User: "@WingMan what's the cheapest court rate?" → "💵 RAG (ActiveSG cache): $8/hr after 9 PM weekdays. Source: ActiveSG booking portal, refreshed today." *(Engine 3)*

### 🩺 Work Chat
- *7:30 AM* — 📅 "Today's schedule: 9:00 AM SGCS conference (Hall 3); 7:00 PM diabetes case-study webinar (online). Reminders fired 30 min before each." *(Engine 1)*
- *11:42 AM* — User: "@WingMan any updates on the new H5N6 flu strain?" → "📰 Two MOH advisories this week: increased H5N6 isolate testing for travelers; 14-day monitoring window for high-risk contacts. Source: moh.gov.sg/advisories." *(Engine 2)*
- *11:44 AM* — User: "@WingMan first-line treatment per NEJM?" → "💊 RAG answer (NEJM only): Oseltamivir remains first-line. 8% resistance reported in H5N6 isolates (Q1 2026). Source: NEJM 2026;390:1234." *(Engine 3)*

---

## Built by NTU DSAI engineers. Grounded in real data pipelines and AI training.

Our team comes from NTU's Data Science & AI program, with production experience in RAG systems, LangGraph multi-agent orchestration, and self-hosted LLM infrastructure. Every gotcha you would hit on day one, we have already hit, debugged, and documented.

✓ **Frontier LLMs** · Claude Opus 4.7, GPT-5, Gemini 2.5, Llama 4
✓ **LangGraph** multi-agent state machines
✓ **RAG** · vector search + Reciprocal Rank Fusion + re-ranking
✓ **Vector DBs** · Pinecone, Weaviate, Qdrant, ChromaDB
✓ **AWS** · Bedrock, Lambda, Step Functions, S3, ECS
✓ **Google Cloud** · Vertex AI, BigQuery, Cloud Run, Pub/Sub
✓ **Data Science** · pandas, scikit-learn, PyTorch, time-series forecasting
✓ **Streaming** · Kafka, Apache Beam, Redis, n8n workflows
✓ **Self-hosted** · UGREEN, Synology, Hetzner, DigitalOcean
✓ **Telegram** supergroup hand-offs + visibleReplies config (undocumented gotcha solved — see [CASE_STUDY.md](CASE_STUDY.md))

---

## Boring tech. Reliable results.

### Engine 1 + 2 stack (lean home setup)
- **Hardware:** UGREEN NAS (or any always-on Linux box)
- **Container:** Docker
- **Agent:** [OpenClaw](https://docs.openclaw.ai)
- **LLM:** [Google Gemini Flash Lite](https://aistudio.google.com/) (free tier)
- **Channel:** [Telegram Bot API](https://core.telegram.org/bots/api)
- **Scheduler:** Linux cron + `bash` + `curl` + `jq`

### Engine 3 + N stack (enterprise)
- **Vector DB:** ChromaDB
- **Multi-agent:** LangGraph
- **Cloud LLM:** AWS Bedrock
- **Frontier LLM:** Claude Opus 4.7
- **Cloud platform:** Vertex AI (Google Cloud)
- **Data science:** PyTorch

Total running cost for Engine 1 + 2: about **$0.04/year** in AI calls. NAS power: ~$8/year. No SaaS subscriptions.

---

## What's in this repo

| Path | Purpose |
|---|---|
| [USE_CASES.md](USE_CASES.md) | All engines explained, with examples |
| [PROJECT_OVERVIEW.md](PROJECT_OVERVIEW.md) | Capstone-grade write-up |
| [SETUP.md](SETUP.md) | End-to-end deployment for forks (60 minutes) |
| [CASE_STUDY.md](CASE_STUDY.md) | The 8-hour debugging story and one-config-flag fix |
| [installation_guide.md](installation_guide.md) | Canonical OpenClaw install reference |
| [openclaw-deployment.md](openclaw-deployment.md) | Full deployment notes for a NAS |
| [bug-report-group-no-reply.md](bug-report-group-no-reply.md) | Original GitHub issue (now RESOLVED) |
| [cron/](cron/) | The 7 scheduled-post bash scripts |
| [cron/README.md](cron/README.md) | Cron scripts user guide |
| [cron/secrets.env.example](cron/secrets.env.example) | Template (real `secrets.env` is gitignored) |

---

## Quick start

```bash
git clone https://github.com/koh-ralph/M6.git
cd M6

# Configure secrets (Telegram bot token, Gemini key, your group ID)
cp cron/secrets.env.example /volume1/docker/openclaw/cron/secrets.env
nano /volume1/docker/openclaw/cron/secrets.env
chmod 600 /volume1/docker/openclaw/cron/secrets.env

# Deploy scripts and schedule them
chmod 700 cron/*.sh
cp -r cron/* /volume1/docker/openclaw/cron/
sudo crontab -e   # paste lines from cron/README.md

# Deploy OpenClaw via Docker (see installation_guide.md)
docker compose up -d openclaw-gateway
```

Full step-by-step: [SETUP.md](SETUP.md). Critical config flag for group replies: [CASE_STUDY.md](CASE_STUDY.md).

---

## The undocumented config flag everyone needs

If you're searching for **"OpenClaw bot doesn't reply in Telegram group"** or **"groups:unmentioned"** — the fix is one undocumented config key. It cost me 8 hours; you can apply it in 30 seconds:

```json
"messages": {
  "groupChat": {
    "visibleReplies": "automatic"
  }
}
```

By default OpenClaw suppresses agent replies in groups to prevent spam. This flag opts in. **Add this to your `openclaw.json`, restart the gateway, group replies start working immediately.**

I filed the upstream issue at [openclaw/openclaw#75494](https://github.com/openclaw/openclaw/issues/75494) and it was confirmed by the maintainer.

---

## Security

- `cron/secrets.env` is gitignored. Never commit the real secrets.
- All credentials live on the deployment host at `chmod 600`.
- If you leak a token in a screenshot or paste, rotate immediately:
  - Telegram bot token: BotFather → /mybots → your bot → API Token → Revoke
  - Gemini API key: https://aistudio.google.com/app/apikey → trash → create new
  - OpenClaw gateway auth: `openssl rand -hex 32` then update `gateway.auth.token`

---

## License

MIT-style. Fork it, adapt the prompts, deploy on your own hardware. If this saves you a debugging day, a star or a "thanks" issue is appreciated.
