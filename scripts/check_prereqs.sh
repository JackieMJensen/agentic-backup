#!/usr/bin/env bash
set -euo pipefail

missing=0
for cmd in restic sqlite3 jq; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "[ERROR] Missing dependency: $cmd"
    missing=1
  fi
done

if [[ "$missing" -ne 0 ]]; then
  echo "[FAIL] Install missing dependencies before running backups."
  exit 1
fi

echo "[OK] All required dependencies are installed."
