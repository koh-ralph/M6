#!/bin/bash
# Monthly note celebrating relationship monthiversary.
# Schedule: 9:00 on the 13th of every month (or whatever date your relationship started).
#
# Set RELATIONSHIP_START_YEAR and RELATIONSHIP_START_MONTH in secrets.env.
# Set PARTNER_NAME and SELF_NAME for personalization.
# Set RELATIONSHIP_STATUS to e.g. "committed relationship, not married, living separately".
set -e
source /volume1/docker/openclaw/cron/secrets.env
PARTNER_NAME="${PARTNER_NAME:-your partner}"
SELF_NAME="${SELF_NAME:-you}"
START_YEAR="${RELATIONSHIP_START_YEAR:-2022}"
START_MONTH="${RELATIONSHIP_START_MONTH:-1}"
START_DAY="${RELATIONSHIP_START_DAY:-1}"
STATUS="${RELATIONSHIP_STATUS:-committed relationship}"
TODAY_YEAR=$(date +%Y); TODAY_MONTH=$(date +%-m)
MONTHS=$(( (TODAY_YEAR - START_YEAR) * 12 + (TODAY_MONTH - START_MONTH) ))
PROMPT="Write a short warm 2-3 sentence note celebrating ${SELF_NAME} and ${PARTNER_NAME}'s monthiversary. They have been together (${STATUS}) for exactly ${MONTHS} months, since day ${START_DAY} of month ${START_MONTH} ${START_YEAR}. Use only the raw number '${MONTHS} months'. Do NOT convert this to years and months. Do NOT use em dashes. Use commas, periods, or 'and' instead. Tone: tender, light, grateful, playful. Output only the message text, no preamble."
MSG=$(curl -sS -m 20 -X POST "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=${GEM_KEY}" -H "Content-Type: application/json" -d "$(jq -n --arg p "$PROMPT" '{contents:[{parts:[{text:$p}]}]}')" | jq -r '.candidates[0].content.parts[0].text // empty')
[ -z "$MSG" ] || [ ${#MSG} -lt 10 ] && MSG="${MONTHS} months together and counting. Grateful for every one of them."
curl -sS -m 15 -X POST "https://api.telegram.org/bot${TG_TOKEN}/sendMessage" -d "chat_id=${TG_CHAT}" --data-urlencode "text=💍 Monthiversary, ${MONTHS} months together

${MSG}" > /dev/null
echo "$(date -Iseconds) sent monthiversary months=$MONTHS" >> /volume1/docker/openclaw/cron/_monthiversary.log
