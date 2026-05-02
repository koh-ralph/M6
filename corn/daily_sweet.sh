#!/bin/bash
# Daily good-morning love message via Gemini.
# Tone: tender, sincere, playful.
# Schedule: 8:00 SGT daily (or whatever you prefer).
#
# Set PARTNER_NAME and SELF_NAME in secrets.env to personalize.
set -e
source /volume1/docker/openclaw/cron/secrets.env
PARTNER_NAME="${PARTNER_NAME:-your partner}"
SELF_NAME="${SELF_NAME:-you}"
LIVE_TOGETHER="${LIVE_TOGETHER:-no}"  # set to "yes" if you and your partner live together
DATE_STAMP=$(date +%Y-%m-%d)
LOG_DIR=/volume1/docker/openclaw/cron/sweet
mkdir -p "$LOG_DIR"
WAKE_GUIDANCE="They live separately, so they do NOT wake up together. Do NOT mention waking up beside them, sharing a bed, or being in the same room in the morning."
[ "$LIVE_TOGETHER" = "yes" ] && WAKE_GUIDANCE=""
PROMPT="Write a short warm 2-3 sentence good-morning love message from ${SELF_NAME} to ${PARTNER_NAME}. They are in a committed relationship. ${WAKE_GUIDANCE} Tone: tender, sincere, playful. No emoji overload (one or two max). Do NOT use em dashes. Use commas, periods, or 'and' instead. Output only the message text, no preamble."
MSG=$(curl -sS -m 20 -X POST "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=${GEM_KEY}" -H "Content-Type: application/json" -d "$(jq -n --arg p "$PROMPT" '{contents:[{parts:[{text:$p}]}]}')" | jq -r '.candidates[0].content.parts[0].text // empty')
[ -z "$MSG" ] || [ ${#MSG} -lt 10 ] && MSG="Good morning. Hope today is gentle to you."
echo "$MSG" > "$LOG_DIR/${DATE_STAMP}.txt"
curl -sS -m 15 -X POST "https://api.telegram.org/bot${TG_TOKEN}/sendMessage" -d "chat_id=${TG_CHAT}" --data-urlencode "text=💕 Good morning ${PARTNER_NAME}

${MSG}" > /dev/null
echo "$(date -Iseconds) sent sweet" >> "$LOG_DIR/_sent.log"
