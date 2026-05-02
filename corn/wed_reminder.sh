#!/bin/bash
# Static weekly reminder for date night. Sent every Monday 10:00 SGT.
# Edit DATE_TEXT to fit your real plans.
set -e
source /volume1/docker/openclaw/cron/secrets.env
DATE_TEXT="💑 Wednesday Date Night Reminder

Hey love, just a reminder that Wednesday is our date night. Looking forward to spending time with you. ❤️"
curl -sS -m 15 -X POST "https://api.telegram.org/bot${TG_TOKEN}/sendMessage" -d "chat_id=${TG_CHAT}" --data-urlencode "text=${DATE_TEXT}" > /dev/null
echo "$(date -Iseconds) sent wed date reminder" >> /volume1/docker/openclaw/cron/_wed_reminder.log
