# WingMan — A Multi-Engine Telegram Bot Platform

**Module 6 Capstone Project · NTU SCTP, Data Science & AI**

---

## Problem statement

Most of us juggle one Telegram chat per relationship in our lives:

- **Family chat:** a partner, kids, parents.
- **Community chat:** sports squads, religious groups, neighbours.
- **Work chat:** clinic teams, customer support, internal ops.

Each chat has its own **rhythms** (anniversaries, daily prayer, weekly games, on-call shifts) AND its own **knowledge needs** (kid's homework, court availability, customer refund policy, medical advisories).

The current options for each room are siloed:
- A reminder app handles rhythms but cannot have a conversation.
- ChatGPT answers questions but doesn't know your area, your inventory, or what you said yesterday.
- A bespoke chatbot per chat means six tools that don't talk to each other AND don't talk to you in the chat you actually live in.
- Your team answers the same 10 customer questions every day. The pricing PDF, the refund policy, the SOP all sit on someone's laptop.

The result: tasks slip, customers wait, family forgets, time evaporates.

This project asks: **what if one Telegram bot identity acted as a different specialist in each room, with the right brain picked automatically by a router?**

---

## Solution

WingMan is one Telegram identity backed by independent specialist engines. Three ship by default — **Scheduler**, **OpenClaw Agent**, and **RAG / Business API** — but the architecture is modular. Bolt on a fourth, fifth, or tenth engine as needs grow. To users it's still one personality. Behind the curtain, each engine is a focused expert.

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
   │Scheduler│  │OpenClaw │ │RAG /    │  │Listener │  │Bring    │
   │         │  │Agent    │ │Business │  │+ Mod    │  │your own │
   │         │  │         │ │API      │  │         │  │         │
   │ ✅ Live │  │ ✅ Live │ │ ✅ Live │  │📋 Design│  │   ∞     │
   └─────────┘  └─────────┘ └─────────┘  └─────────┘  └─────────┘
```

| Engine | Role | What it's best at | Tech | Status |
|---|---|---|---|---|
| **1. ⏰ Scheduler** | Daily rituals on autopilot | Reminders, daily devotion, anniversaries, kids' homework prompts, motivation quotes | Linux cron + bash + curl + Gemini API | ✅ Live |
| **2. 💬 OpenClaw Agent** | Answers when you ask | Open-ended Q&A, memory, conversational planning, "where to eat", "summarise the news" | OpenClaw + Google Gemini Flash Lite | ✅ Live |
| **3. 📚 RAG / Business API** | Knows your business | Customer FAQs, live order status, internal SOPs, journal-grounded answers, community ops | Vector DB (Chroma/Pinecone) + LangGraph + your APIs | ✅ Live |
| **4. 👁 Listener / Mod** | Silent intelligence | Spam removal, inappropriate-content flagging, follow-ups on broken commitments, weekly summaries | Custom Python daemon OR off-the-shelf moderation bot | 📋 Designed |
| **N. 🔌 Bring your own** | Voice / image / webhooks | Voice transcription, image generation, private LLMs, any webhook describable in JSON | Open-ended | Open architecture |

The bot the user sees is one identity. Behind it, multiple systems collaborate. Each engine fails differently, so when one breaks the others still work — defense in depth, by design.

---

## Three rooms, three brains, one bot

The same engines combine differently depending on which chat WingMan is invited into. Same Telegram username; different specialist surfaces in each room.

### 👨‍👩‍👧 Family chat
A partner, kids, daily routines.

| Time | Trigger | What WingMan does | Engine |
|---|---|---|---|
| 7:00 AM | Cron fires | "💖 Reminder for the family today: 'Love one another deeply, from the heart.' (1 Peter 4:8). One small kindness goal each. What's yours?" | 1 |
| 6:30 PM | Mention | "@WingMan where should we go for dinner tonight?" → "🍜 Som Tam Lake just opened on East Coast (4.6★). Outdoor seating, kid-friendly, ~$12/pax. Want me to check availability for 7 PM?" | 2 |
| 8:00 PM | Mention | "@WingMan help with Primary 4 fractions homework" → uses MOE syllabus to step through LCM and conversion | 3 |

### 🏓 Community chat
A sports squad, hobby group, neighbourhood.

| Time | Trigger | What WingMan does | Engine |
|---|---|---|---|
| 3:00 PM | Cron fires | "🏓 Tonight's pickleball: 7:00 PM at Bishan Sports Hall, Court 3. 6 players RSVP'd." | 1 |
| 4:14 PM | Mention | "@WingMan which courts are free Sat morning?" → enumerates free venues | 2 |
| 4:17 PM | Mention | "@WingMan cheapest court rate?" → pulls from ActiveSG live cache, $8/hr after 9 PM weekdays | 3 |

### 🩺 Work chat
A clinic team, customer support, internal ops.

| Time | Trigger | What WingMan does | Engine |
|---|---|---|---|
| 7:30 AM | Cron fires | "📅 Today's schedule: 9:00 AM SGCS conference; 7:00 PM diabetes case-study webinar. Reminders 30 min before." | 1 |
| 11:42 AM | Mention | "@WingMan H5N6 flu strain updates?" → MOH advisories summarised, source-cited | 2 |
| 11:44 AM | Mention | "@WingMan first-line treatment per NEJM?" → grounded ONLY in NEJM, no external opinions | 3 |

---

## Built by NTU DSAI engineers

Production experience in:

- **Frontier LLMs**: Claude Opus 4.7, GPT-5, Gemini 2.5, Llama 4
- **LangGraph** multi-agent state machines
- **RAG**: vector search + Reciprocal Rank Fusion + re-ranking
- **Vector DBs**: Pinecone, Weaviate, Qdrant, ChromaDB
- **AWS**: Bedrock, Lambda, Step Functions, S3, ECS
- **Google Cloud**: Vertex AI, BigQuery, Cloud Run, Pub/Sub
- **Data Science**: pandas, scikit-learn, PyTorch, time-series forecasting
- **Streaming**: Kafka, Apache Beam, Redis, n8n workflows
- **Self-hosted infra**: UGREEN, Synology, Hetzner, DigitalOcean
- **Telegram**: supergroup hand-offs, the undocumented `visibleReplies` gotcha (see [CASE_STUDY.md](CASE_STUDY.md))

---

## Technical architecture

### Engine 1 + 2 stack (lean home setup)

- **Hardware:** Any always-on Linux box. Tested on UGREEN NASync DXP4800 Plus (Intel N100)
- **Container:** Docker + Docker Compose
- **Agent:** [OpenClaw](https://docs.openclaw.ai) (self-hosted)
- **LLM:** [Google Gemini Flash Lite](https://aistudio.google.com/) (free tier sufficient)
- **Channel:** [Telegram Bot API](https://core.telegram.org/bots/api)
- **Remote access:** [Tailscale](https://tailscale.com/) (free)
- **Scheduler:** Linux cron + `bash` + `curl` + `jq`

Total running cost for Engine 1 + 2: about **$0.04/year** in AI calls. NAS power: ~$8/year. Telegram and Tailscale: free tier. No SaaS subscriptions.

### Engine 3 + N stack (enterprise extension)

- **Vector DB:** ChromaDB / Pinecone / Weaviate / Qdrant
- **Multi-agent orchestration:** LangGraph
- **Cloud LLMs:** AWS Bedrock, Vertex AI, Claude Opus 4.7, GPT-5
- **Data science:** pandas, scikit-learn, PyTorch
- **Streaming:** Kafka, Apache Beam, Redis, n8n
- **Bring-your-own:** any webhook describable in JSON

### Security

- Bot tokens, gateway auth tokens, API keys live in chmod-600 files outside the git repo
- A `.gitignore` blocks every secret pattern
- All credentials rotated whenever they appear in screenshots or chat
- The gateway listens only on the LAN + Tailscale interfaces, never the public internet
- The OpenClaw security audit was run; warnings reviewed and either fixed or accepted with documented reasons

---

## Engineering case study — the group-reply bug

The most instructive part of this project was a bug spent ~8 hours fighting before solving.

**Symptom:** OpenClaw's bot replied perfectly in 1:1 DM but went completely silent when @-mentioned in a Telegram group. The bot received messages (👀 reactions appeared, "typing…" indicator showed, the agent ran), but no text reply was ever delivered to the group.

**Failed hypotheses (each cost time):**
1. BotFather Privacy Mode — already disabled
2. Bot admin permissions — already admin with Send Messages
3. Group chat ID after supergroup migration — already updated
4. `groupPolicy: "open"` (per existing GitHub issues) — already applied
5. `groupAllowFrom` numeric user ID — already applied
6. Pairing system from a community article — turned out to be DM-only
7. IPv6 / Docker network hangs — applied `--dns-result-order=ipv4first`, no fix
8. Gateway auth token mismatch — turned out to be unrelated

**The actual fix** came from filing an upstream GitHub issue and getting a maintainer response. The cause: OpenClaw **intentionally suppresses** the agent's final reply in groups by default to prevent spam. The opt-in is one undocumented config key:

```json
"messages": {
  "groupChat": {
    "visibleReplies": "automatic"
  }
}
```

After adding that and restarting the gateway, group replies started working immediately. The full story is in [CASE_STUDY.md](CASE_STUDY.md).

**Lessons:**
- Read the official docs first, but accept that not everything is in them.
- File the issue early; the maintainer's one-paragraph reply saved hours of further trial-and-error.
- A "DM works, group silent" pattern is a recognizable class of bug across messaging platforms; document it for the next person.
- Sometimes the "smoking gun" log line is a red herring (`groups:unmentioned` was a state flag, not a drop reason).

---

## What's in this repo

| Path | Purpose |
|---|---|
| [README.md](README.md) | Quick-start landing page |
| [PROJECT_OVERVIEW.md](PROJECT_OVERVIEW.md) | This file (the capstone pitch) |
| [USE_CASES.md](USE_CASES.md) | All engines explained, with examples |
| [CASE_STUDY.md](CASE_STUDY.md) | Detailed walkthrough of the group-reply bug |
| [SETUP.md](SETUP.md) | Step-by-step deployment for someone forking this repo |
| [installation_guide.md](installation_guide.md) | Canonical OpenClaw install reference used during this project |
| [openclaw-deployment.md](openclaw-deployment.md) | Full deployment notes for the NAS |
| [bug-report-group-no-reply.md](bug-report-group-no-reply.md) | Original bug report body (now marked RESOLVED) |
| [cron/](cron/) | The 7 scheduled-post bash scripts |
| [cron/README.md](cron/README.md) | Cron scripts user guide |
| [cron/secrets.env.example](cron/secrets.env.example) | Template for secrets (real file is gitignored) |

---

## What I learned

- How to design a multi-engine bot platform where each engine fails independently, so the system stays useful even when one component breaks
- How to bridge a hosted AI agent (OpenClaw) with deterministic shell scheduling so reliability doesn't depend on a single system
- How to operate Telegram Bot API directly via curl as a fallback when a higher-level abstraction breaks
- How to file an actionable upstream issue and turn the response into an enduring fix
- How to manage secrets across multiple mechanisms (in-app config, shell scripts, vector DB credentials) without leaking them
- How to design for graceful degradation (every AI call has a static fallback)
- How to position the same technical core as solutions for three different audiences (family, community, work) without fragmenting the codebase

---

## Acknowledgements

- OpenClaw maintainers (@clawsweeper) for the timely answer that resolved the group-reply bug
- Google AI Studio for the free-tier Gemini Flash Lite access
- Telegram for the Bot API platform that has been stable for over a decade
- NTU SCTP Data Science & AI program for the curriculum that made this work feasible
