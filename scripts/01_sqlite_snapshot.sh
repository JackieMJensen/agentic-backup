#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="${1:-/etc/backup-stack/backup.env}"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "[ERROR] Missing env file: $ENV_FILE"
  exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

: "${SQLITE_STAGING_DIR:?Missing SQLITE_STAGING_DIR}"
: "${SQLITE_SOURCES_FILE:?Missing SQLITE_SOURCES_FILE}"

if [[ ! -f "$SQLITE_SOURCES_FILE" ]]; then
  echo "[INFO] SQLite sources file not found; skipping SQLite snapshot stage"
  exit 0
fi

if ! grep -Eq '^[[:space:]]*[^#[:space:]]' "$SQLITE_SOURCES_FILE"; then
  echo "[INFO] SQLite sources file is empty; skipping SQLite snapshot stage"
  exit 0
fi

rm -rf "$SQLITE_STAGING_DIR"
mkdir -p "$SQLITE_STAGING_DIR"
TS="$(date -u +%Y%m%dT%H%M%SZ)"

while IFS='|' read -r DB_KEY DB_PATH; do
  [[ -z "${DB_KEY:-}" || "${DB_KEY:0:1}" == "#" ]] && continue

  if [[ ! -f "$DB_PATH" ]]; then
    echo "[WARN] SQLite source not found for $DB_KEY: $DB_PATH"
    continue
  fi

  OUT_DIR="$SQLITE_STAGING_DIR/$DB_KEY"
  OUT_DB="$OUT_DIR/${DB_KEY}-${TS}.db"
  mkdir -p "$OUT_DIR"

  echo "[INFO] Snapshotting $DB_KEY"
  sqlite3 "$DB_PATH" ".timeout 5000" "VACUUM INTO '$OUT_DB';"

  echo "[INFO] Integrity check: $OUT_DB"
  CHECK_RESULT="$(sqlite3 "$OUT_DB" "PRAGMA integrity_check;")"
  if [[ "$CHECK_RESULT" != "ok" ]]; then
    echo "[ERROR] Integrity check failed for $OUT_DB: $CHECK_RESULT"
    exit 2
  fi

  echo "[OK] Snapshot complete: $OUT_DB"
done < "$SQLITE_SOURCES_FILE"

echo "[DONE] SQLite snapshot stage complete"
