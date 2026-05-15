# Backup Restore Guide

## 1) Load config
```bash
source /etc/backup-stack/backup.env
export RESTIC_REPOSITORY AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_DEFAULT_REGION AWS_ENDPOINT_URL RESTIC_PASSWORD_FILE
```

## 2) List snapshots
```bash
restic snapshots
```

## 3) Restore all content from a snapshot
```bash
mkdir -p /tmp/restore-full
restic restore <snapshot_id> --target /tmp/restore-full
```

## 4) Restore specific paths
SQLite staging path:
```bash
mkdir -p /tmp/restore-sqlite
restic restore <snapshot_id> --target /tmp/restore-sqlite --include /var/lib/backup-stack/sqlite-staging
```

Example application path:
```bash
mkdir -p /tmp/restore-app
restic restore <snapshot_id> --target /tmp/restore-app --include /var/lib/collective-crm
```

## 5) Verify SQLite integrity
```bash
sqlite3 /path/to/restored.db "PRAGMA integrity_check;"
```
Expected: `ok`

## 6) Safety
- Restore to temporary paths first.
- Validate before replacing production files.
- Keep the restic password file readable only by root.
