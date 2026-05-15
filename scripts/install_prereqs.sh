#!/usr/bin/env bash
set -euo pipefail

need_cmd() { ! command -v "$1" >/dev/null 2>&1; }

MISSING=()
for c in sqlite3 restic jq curl; do
  if need_cmd "$c"; then MISSING+=("$c"); fi
done

if [[ ${#MISSING[@]} -eq 0 ]]; then
  echo "[OK] All dependencies already installed"
  exit 0
fi

echo "[INFO] Missing: ${MISSING[*]}"

if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y "${MISSING[@]}"
else
  echo "[ERROR] Unsupported package manager. Install manually: ${MISSING[*]}"
  exit 1
fi

echo "[DONE] Dependency install complete"
