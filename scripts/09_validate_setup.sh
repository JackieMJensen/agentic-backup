#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="${1:-/etc/backup-stack/backup.env}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

"$SCRIPT_DIR/check_prereqs.sh"

[[ -f "$ENV_FILE" ]] || { echo "[ERROR] Missing env file: $ENV_FILE"; exit 1; }

# shellcheck disable=SC1091
source "$ENV_FILE"

: "${RESTIC_REPOSITORY:?Missing RESTIC_REPOSITORY in env file}"
: "${AWS_ACCESS_KEY_ID:?Missing AWS_ACCESS_KEY_ID in env file}"
: "${AWS_SECRET_ACCESS_KEY:?Missing AWS_SECRET_ACCESS_KEY in env file}"
: "${RESTIC_PASSWORD_FILE:?Missing RESTIC_PASSWORD_FILE in env file}"

[[ -f "$RESTIC_PASSWORD_FILE" ]] || { echo "[ERROR] Missing restic password file: $RESTIC_PASSWORD_FILE"; exit 1; }
[[ -s "$RESTIC_PASSWORD_FILE" ]] || { echo "[ERROR] Restic password file is empty: $RESTIC_PASSWORD_FILE"; exit 1; }

sqlite_count=0
folder_count=0

if [[ -f "${SQLITE_SOURCES_FILE:-}" ]]; then
  while IFS='|' read -r DB_KEY DB_PATH; do
    [[ -z "${DB_KEY:-}" || "${DB_KEY:0:1}" == "#" ]] && continue
    ((sqlite_count+=1))
    [[ -f "$DB_PATH" ]] || { echo "[ERROR] Missing SQLite source for $DB_KEY: $DB_PATH"; exit 1; }
  done < "$SQLITE_SOURCES_FILE"
fi

if [[ -f "${FOLDER_SOURCES_FILE:-}" ]]; then
  while IFS= read -r SRC; do
    [[ -z "${SRC:-}" || "${SRC:0:1}" == "#" ]] && continue
    ((folder_count+=1))
    [[ -e "$SRC" ]] || { echo "[ERROR] Missing folder source: $SRC"; exit 1; }
  done < "$FOLDER_SOURCES_FILE"
fi

if [[ "$sqlite_count" -eq 0 && "$folder_count" -eq 0 ]]; then
  echo "[ERROR] No backup sources configured. Add at least one SQLite DB or folder path."
  exit 1
fi

echo "[OK] Setup validation passed"
