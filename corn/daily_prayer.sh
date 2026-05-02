#!/bin/bash
# Daily Protestant prayer to the configured Telegram group via Gemini.
# Falls back to a static prayer if Gemini fails or returns junk.
# Schedule: between 7:00 and 7:30 SGT daily, via crontab on the NAS:
#   0 7 * * * sleep $((RANDOM \% 1800)) && /volume1/docker/openclaw/cron/daily_prayer.sh \
#       >> /volume1/docker/openclaw/cron/prayers/_cron.log 2>&1
set -e
source /volume1/docker/openclaw/cron/secrets.env
DAY_OF_YEAR=$(date +%j)
DATE_STAMP=$(date +%Y-%m-%d)
LOG_DIR=/volume1/docker/openclaw/cron/prayers
mkdir -p "$LOG_DIR"
THEMES=("family" "love" "care" "patience" "forgiveness" "kindness" "gentleness" "faithfulness" "joy" "peace" "self-control" "goodness" "humility" "gratitude" "unity" "service" "compassion" "perseverance" "hope" "fruit of the spirit")
THEME=${THEMES[$((DAY_OF_YEAR % ${#THEMES[@]}))]}
PROMPT="Generate a short Protestant Christian prayer (3-4 sentences) for day ${DAY_OF_YEAR} of the year. Tradition: Protestant evangelical (Anglican, Methodist, Baptist, Pentecostal influence). Theme: ${THEME}. Include one relevant Bible verse with reference (NIV or ESV). Tone: warm, encouraging, suitable for a family group chat. Do NOT use em dashes. Use commas, periods, or 'and' instead. Output only the prayer text, no preamble, no markdown headers, no quotation marks around the whole thing."
PRAYER=$(curl -sS -m 20 -X POST "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=${GEM_KEY}" -H "Content-Type: application/json" -d "$(jq -n --arg p "$PROMPT" '{contents:[{parts:[{text:$p}]}]}')" | jq -r '.candidates[0].content.parts[0].text // empty')
if [ -z "$PRAYER" ] || [ ${#PRAYER} -lt 30 ]; then
  PRAYER="Lord, bless this day. Watch over each of us, give us peace, and help us walk in love. In Jesus name, Amen."
  echo "$(date -Iseconds) FALLBACK used" >> "$LOG_DIR/_failures.log"
fi
echo "$PRAYER" > "$LOG_DIR/${DATE_STAMP}.txt"
curl -sS -m 15 -X POST "https://api.telegram.org/bot${TG_TOKEN}/sendMessage" -d "chat_id=${TG_CHAT}" --data-urlencode "text=🙏 Daily Prayer (Day ${DAY_OF_YEAR})

${PRAYER}" > /dev/null
echo "$(date -Iseconds) sent prayer day=$DAY_OF_YEAR theme=$THEME" >> "$LOG_DIR/_sent.log"
