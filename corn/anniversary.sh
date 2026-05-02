#!/bin/bash
# Yearly relationship anniversary post.
# Schedule: 9:00 on the day each year matching your relationship start date.
#
# Set RELATIONSHIP_START_YEAR, PARTNER_NAME, SELF_NAME, RELATIONSHIP_STATUS in secrets.env.
set -e
source /volume1/docker/openclaw/cron/secrets.env
PARTNER_NAME="${PARTNER_NAME:-your partner}"
SELF_NAME="${SELF_NAME:-you}"
START_YEAR="${RELATIONSHIP_START_YEAR:-2022}"
STATUS="${RELATIONSHIP_STATUS:-committed relationship}"
TODAY_YEAR=$(date +%Y)
YEARS=$(( TODAY_YEAR - START_YEAR ))
PROMPT="Write a short heartfelt relationship anniversary message (2-3 sentences) celebrating ${SELF_NAME} and ${PARTNER_NAME}'s ${YEARS} years together (${STATUS}). Tone: warm, grateful, joyful, playful. Do NOT use em dashes. Use commas, periods, or 'and' instead. Output only the message text, no preamble."
MSG=$(curl -sS -m 20 -X POST "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=${GEM_KEY}" -H "Content-Type: application/json" -d "$(jq -n --arg p "$PROMPT" '{contents:[{parts:[{text:$p}]}]}')" | jq -r '.candidates[0].content.parts[0].text // empty')
[ -z "$MSG" ] || [ ${#MSG} -lt 10 ] && MSG="${YEARS} years together. Grateful beyond words."
curl -sS -m 15 -X POST "https://api.telegram.org/bot${TG_TOKEN}/sendMessage" -d "chat_id=${TG_CHAT}" --data-urlencode "text=💝 Happy ${YEARS}-Year Anniversary, ${SELF_NAME} and ${PARTNER_NAME}

${MSG}" > /dev/null
echo "$(date -Iseconds) sent anniversary years=$YEARS" >> /volume1/docker/openclaw/cron/_anniversary.log
