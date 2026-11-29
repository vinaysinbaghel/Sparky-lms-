#!/usr/bin/env bash
# ==============================================================================
# Sparky LMS — Production Database Automated Backup Script
# Performs non-blocking, consistent InnoDB snapshot with gzip compression,
# integrity validation, and automated retention cleanup.
# ==============================================================================

set -euo pipefail

# 1. Resolve Configuration from Environment
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-sparky_lms}"
DB_USER="${DB_USER:-sparky_user}"
DB_PASSWORD="${DB_PASSWORD:-}"
BACKUP_DIR="${BACKUP_DIR:-/var/backups/sparky-lms}"
RETENTION_DAYS="${RETENTION_DAYS:-14}"

if [ -z "${DB_PASSWORD}" ]; then
    echo "[ERROR] DB_PASSWORD environment variable is empty." >&2
    exit 1
fi

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_backup_${TIMESTAMP}.sql.gz"

mkdir -p "${BACKUP_DIR}"
chmod 700 "${BACKUP_DIR}"

echo "[INFO] Starting database backup for '${DB_NAME}' at ${TIMESTAMP}..."

# 2. Select Dump Binary (mariadb-dump preferred, fallback to mysqldump)
DUMP_BIN="mysqldump"
if command -v mariadb-dump >/dev/null 2>&1; then
    DUMP_BIN="mariadb-dump"
elif ! command -v mysqldump >/dev/null 2>&1; then
    echo "[ERROR] Neither mariadb-dump nor mysqldump was found in PATH." >&2
    exit 1
fi

# 3. Execute Snapshot with Non-blocking Single-Transaction & Quick Buffering
MYSQL_PWD="${DB_PASSWORD}" "${DUMP_BIN}" \
    --host="${DB_HOST}" \
    --port="${DB_PORT}" \
    --user="${DB_USER}" \
    --single-transaction \
    --quick \
    --routines \
    --triggers \
    --events \
    --default-character-set=utf8mb4 \
    --max-allowed-packet=512M \
    "${DB_NAME}" | gzip -c > "${BACKUP_FILE}"

# 4. Verify Archive Integrity & File Size
if [ ! -s "${BACKUP_FILE}" ]; then
    echo "[CRITICAL ERROR] Backup file is empty or missing: ${BACKUP_FILE}" >&2
    rm -f "${BACKUP_FILE}"
    exit 1
fi

if ! gzip -t "${BACKUP_FILE}" 2>/dev/null; then
    echo "[CRITICAL ERROR] Backup gzip archive is corrupted: ${BACKUP_FILE}" >&2
    rm -f "${BACKUP_FILE}"
    exit 1
fi

chmod 600 "${BACKUP_FILE}"
BACKUP_SIZE=$(ls -lh "${BACKUP_FILE}" | awk '{print $5}')
echo "[SUCCESS] Backup completed and validated: ${BACKUP_FILE} (${BACKUP_SIZE})"

# 5. Automated Retention Cleanup
if [ -d "${BACKUP_DIR}" ]; then
    echo "[INFO] Cleaning up backups older than ${RETENTION_DAYS} days..."
    find "${BACKUP_DIR}" -name "${DB_NAME}_backup_*.sql.gz" -type f -mtime "+${RETENTION_DAYS}" -exec rm -f {} +
fi

echo "[INFO] Backup operation finished successfully."
exit 0
