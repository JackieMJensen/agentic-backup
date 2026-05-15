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

export RESTIC_REPOSITORY AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_DEFAULT_REGION AWS_ENDPOINT_URL RESTIC_PASSWORD_FILE

"$SCRIPT_DIR/03_restic_retention.sh" "$ENV_FILE"
"$SCRIPT_DIR/04_restic_check.sh" "$ENV_FILE"

echo "[DONE] Maintenance run finished"
