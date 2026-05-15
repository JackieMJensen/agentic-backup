#!/usr/bin/env bash
set -euo pipefail

SECRETS_FILE="/etc/backup-stack/secrets/telegram.env"
FAILED_UNIT="${1:-unknown-unit}"
HOSTNAME_VAL="$(hostname)"
TS="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

if [[ ! -f "$SECRETS_FILE" ]]; then
  echo "[WARN] Missing $SECRETS_FILE; cannot send Telegram alert"
  exit 0
fi

# shellcheck disable=SC1090
source "$SECRETS_FILE"

if [[ -z "${TELEGRAM_BOT_TOKEN:-}" || -z "${TELEGRAM_CHAT_ID:-}" ]]; then
  echo "[WARN] TELEGRAM_BOT_TOKEN or TELEGRAM_CHAT_ID missing; cannot send alert"
  exit 0
fi

MSG="🚨 Backup job failed
Host: ${HOSTNAME_VAL}
Unit: ${FAILED_UNIT}
Time: ${TS}
Check: sudo journalctl -u ${FAILED_UNIT} -n 100 --no-pager"

RESP="$(curl -sS -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage"   -d "chat_id=${TELEGRAM_CHAT_ID}"   --data-urlencode "text=${MSG}"   -d "disable_web_page_preview=true")"

if ! jq -e '.ok == true' >/dev/null 2>&1 <<<"$RESP"; then
  echo "[ERROR] Telegram send failed: $RESP"
  exit 1
fi

echo "[OK] Failure alert sent for ${FAILED_UNIT}"
