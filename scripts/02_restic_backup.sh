#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="${1:-/etc/backup-stack/backup.env}"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "[ERROR] Missing env file: $ENV_FILE"
  exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

: "${RESTIC_REPOSITORY:?Missing RESTIC_REPOSITORY}"
: "${RESTIC_PASSWORD_FILE:?Missing RESTIC_PASSWORD_FILE}"

BACKUP_PATHS=()

if [[ -d "${SQLITE_STAGING_DIR:-}" ]] && find "$SQLITE_STAGING_DIR" -type f | grep -q .; then
  BACKUP_PATHS+=("$SQLITE_STAGING_DIR")
fi

if [[ -f "${FOLDER_SOURCES_FILE:-}" ]]; then
  while IFS= read -r SRC; do
    [[ -z "${SRC:-}" || "${SRC:0:1}" == "#" ]] && continue
    if [[ ! -e "$SRC" ]]; then
      echo "[WARN] Folder source not found: $SRC"
      continue
    fi
    BACKUP_PATHS+=("$SRC")
  done < "$FOLDER_SOURCES_FILE"
fi

if [[ ${#BACKUP_PATHS[@]} -eq 0 ]]; then
  echo "[ERROR] No backup sources resolved. Configure SQLite and/or folder sources first."
  exit 1
fi

echo "[INFO] Backing up paths:"
printf ' - %s
' "${BACKUP_PATHS[@]}"

restic backup   --tag "sqlite"   --tag "files"   --tag "${BACKUP_TAG_HOST:-host-unknown}"   --tag "${BACKUP_TAG_ENV:-env-unknown}"   "${BACKUP_PATHS[@]}"

echo "[DONE] Restic backup complete"
