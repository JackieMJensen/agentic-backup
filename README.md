# Backup Stack (Single Host, Hetzner S3, Restic)

This package sets up a simple single-host backup stack with:
- SQLite snapshots + integrity checks
- Restic backup to Hetzner S3-compatible Object Storage
- Local root-only restic password file
- systemd timers for automated runs
- optional Telegram failure alerts

## Schedule
- Backup timer: daily around **00:00 UTC** (`RandomizedDelaySec=300`)
- Maintenance timer: daily around **02:30 UTC** (`RandomizedDelaySec=600`)

## Folder layout
- `/opt/backup-stack` — scripts, docs, and systemd templates
- `/etc/backup-stack` — runtime config and source inventories
- `/etc/backup-stack/secrets` — root-only secrets
- `/var/lib/backup-stack` — SQLite staging area
- `/var/log/backup-stack` — logs (reserved for future use)

## Prerequisites
- Linux host with root access
- Access to a Hetzner Object Storage bucket
- Restic password chosen by the operator

## Quick install
```bash
chmod +x install.sh
./install.sh
```

Then fill real values:
- `/etc/backup-stack/backup.env`
- `/etc/backup-stack/sqlite_sources.txt`
- `/etc/backup-stack/folder_sources.txt`
- `/etc/backup-stack/secrets/restic-password`
- `/etc/backup-stack/secrets/telegram.env` (optional, for failure alerts)

## Initial validation and first run
```bash
/opt/backup-stack/scripts/09_validate_setup.sh
/opt/backup-stack/scripts/run_backup.sh
```

## Enable automation
```bash
sudo systemctl enable --now backup-stack-backup.timer backup-stack-maintenance.timer
systemctl list-timers --all | grep -E 'backup-stack-(backup|maintenance)'
```

## Updating sources later
Edit either inventory file:
- `/etc/backup-stack/sqlite_sources.txt`
- `/etc/backup-stack/folder_sources.txt`

No script code change is required.
# agentic-backup
