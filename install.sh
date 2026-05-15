#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="/opt/backup-stack"
CONFIG_DIR="/etc/backup-stack"
SECRETS_DIR="$CONFIG_DIR/secrets"
DATA_DIR="/var/lib/backup-stack"
LOG_DIR="/var/log/backup-stack"

printf '[INFO] Deploying backup stack
'
sudo install -d -m 755 "$APP_DIR" "$APP_DIR/scripts" "$APP_DIR/systemd" "$APP_DIR/docs"
sudo install -d -m 755 "$CONFIG_DIR" "$DATA_DIR" "$LOG_DIR"
sudo install -d -m 700 "$SECRETS_DIR"

sudo cp -f "$REPO_DIR"/scripts/* "$APP_DIR/scripts/"
sudo cp -f "$REPO_DIR"/systemd/* "$APP_DIR/systemd/"
sudo cp -f "$REPO_DIR"/docs/* "$APP_DIR/docs/"

[[ -f "$CONFIG_DIR/backup.env" ]] || sudo cp -f "$REPO_DIR/config/backup.env.example" "$CONFIG_DIR/backup.env"
[[ -f "$CONFIG_DIR/sqlite_sources.txt" ]] || sudo cp -f "$REPO_DIR/config/sqlite_sources.txt.example" "$CONFIG_DIR/sqlite_sources.txt"
[[ -f "$CONFIG_DIR/folder_sources.txt" ]] || sudo cp -f "$REPO_DIR/config/folder_sources.txt.example" "$CONFIG_DIR/folder_sources.txt"
[[ -f "$SECRETS_DIR/restic-password" ]] || sudo cp -f "$REPO_DIR/secrets/restic-password.example" "$SECRETS_DIR/restic-password"
[[ -f "$SECRETS_DIR/telegram.env" ]] || sudo cp -f "$REPO_DIR/secrets/telegram.env.example" "$SECRETS_DIR/telegram.env"

sudo chmod +x "$APP_DIR/scripts/"*.sh
sudo chmod 600 "$SECRETS_DIR/restic-password" "$SECRETS_DIR/telegram.env"

printf '[INFO] Installing dependencies
'
"$APP_DIR/scripts/install_prereqs.sh"

printf '[INFO] Installing systemd unit files
'
sudo cp -f "$APP_DIR/systemd/backup-stack-backup.service" /etc/systemd/system/
sudo cp -f "$APP_DIR/systemd/backup-stack-backup.timer" /etc/systemd/system/
sudo cp -f "$APP_DIR/systemd/backup-stack-maintenance.service" /etc/systemd/system/
sudo cp -f "$APP_DIR/systemd/backup-stack-maintenance.timer" /etc/systemd/system/
sudo cp -f "$APP_DIR/systemd/backup-stack-alert@.service" /etc/systemd/system/
sudo systemctl daemon-reload

cat <<'EOF'
[DONE] Deployment complete.
Next steps:
1) Edit /etc/backup-stack/backup.env
2) Edit source inventories under /etc/backup-stack/
3) Put the real password in /etc/backup-stack/secrets/restic-password
4) Validate setup:
   /opt/backup-stack/scripts/09_validate_setup.sh
5) Run first backup:
   /opt/backup-stack/scripts/run_backup.sh
6) Enable timers:
   sudo systemctl enable --now backup-stack-backup.timer backup-stack-maintenance.timer
EOF
