#!/bin/bash
# Yearly birthday greeting for your partner.
# Schedule: 9:00 on their birthday (set the date in your crontab line).
#
# Set PARTNER_NAME and SELF_NAME in secrets.env.
set -e
source /volume1/docker/openclaw/cron/secrets.env
PARTNER_NAME="${PARTNER_NAME:-your partner}"
SELF_NAME="${SELF_NAME:-their partner}"
PROMPT="Write a short warm birthday greeting (2-3 sentences) for ${PARTNER_NAME}, from ${SELF_NAME} and the family. Tone: cheerful, loving, encouraging. Do NOT use em dashes. Use commas, periods, or 'and' instead. Output only the message text, no preamble."
MSG=$(curl -sS -m 20 -X POST "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=${GEM_KEY}" -H "Content-Type: application/json" -d "$(jq -n --arg p "$PROMPT" '{contents:[{parts:[{text:$p}]}]}')" | jq -r '.candidates[0].content.parts[0].text // empty')
[ -z "$MSG" ] || [ ${#MSG} -lt 10 ] && MSG="Happy birthday ${PARTNER_NAME}! Wishing you a year full of joy, peace, and laughter."
curl -sS -m 15 -X POST "https://api.telegram.org/bot${TG_TOKEN}/sendMessage" -d "chat_id=${TG_CHAT}" --data-urlencode "text=🎂 Happy Birthday ${PARTNER_NAME}!

${MSG}" > /dev/null
echo "$(date -Iseconds) sent partner birthday" >> /volume1/docker/openclaw/cron/_birthday_partner.log
