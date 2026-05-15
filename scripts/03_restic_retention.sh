#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="${1:-/etc/backup-stack/backup.env}"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "[ERROR] Missing env file: $ENV_FILE"
  exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

ARGS=(forget --prune)

[[ -n "${KEEP_LAST:-}" ]] && ARGS+=(--keep-last "$KEEP_LAST")
[[ -n "${KEEP_DAILY:-}" ]] && ARGS+=(--keep-daily "$KEEP_DAILY")
[[ -n "${KEEP_WEEKLY:-}" ]] && ARGS+=(--keep-weekly "$KEEP_WEEKLY")
[[ -n "${KEEP_MONTHLY:-}" ]] && ARGS+=(--keep-monthly "$KEEP_MONTHLY")

restic "${ARGS[@]}"

echo "[DONE] Retention/prune complete"
