#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# scripts/backup-db.sh — MySQL database backup
#
# Usage:
#   bash scripts/backup-db.sh
#
# For automated daily backups, add to crontab:
#   0 2 * * * /path/to/hr-system/scripts/backup-db.sh >> /var/log/hr-backup.log 2>&1
#
# Backups are stored in ./backups/ and kept for 30 days.
# ─────────────────────────────────────────────────────────────────────────────

set -euo pipefail

BACKUP_DIR="$(dirname "$0")/../backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
FILENAME="hr_system_${TIMESTAMP}.sql"

DB_HOST="${DB_HOST:-localhost}"
DB_USER="${DB_USER:-root}"
DB_PASS="${DB_PASS:-root123}"   # fallback default
DB_NAME="${DB_NAME:-hr_system}"
CONTAINER="${DB_CONTAINER:-hr_db}"

mkdir -p "$BACKUP_DIR"

echo "[$(date)] Starting backup → ${FILENAME}"

# Dump from Docker container
docker exec "$CONTAINER" \
  mysqldump -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" \
  --single-transaction --routines --triggers \
  > "${BACKUP_DIR}/${FILENAME}"

# Compress
gzip "${BACKUP_DIR}/${FILENAME}"
echo "[$(date)] Backup saved: ${BACKUP_DIR}/${FILENAME}.gz"

# Prune old backups (keep 30 days)
find "$BACKUP_DIR" -name "hr_system_*.sql.gz" -mtime +30 -delete
echo "[$(date)] Old backups pruned"
