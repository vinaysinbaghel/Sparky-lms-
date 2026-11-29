#!/usr/bin/env bash
# ==============================================================================
# Sparky LMS — Production Database Restoration Script
# Validates archive integrity, performs pre-restore checks, restores SQL dump
# into target MariaDB/MySQL database, and verifies table counts.
# ==============================================================================

set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 <backup_file.sql | backup_file.sql.gz> [target_db_name]" >&2
    exit 1
fi

BACKUP_FILE="$1"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${2:-${DB_NAME:-sparky_lms}}"
DB_USER="${DB_USER:-sparky_user}"
DB_PASSWORD="${DB_PASSWORD:-}"

if [ ! -f "${BACKUP_FILE}" ]; then
    echo "[ERROR] Backup file not found: ${BACKUP_FILE}" >&2
    exit 1
fi

if [ -z "${DB_PASSWORD}" ]; then
    echo "[ERROR] DB_PASSWORD environment variable is empty." >&2
    exit 1
fi

# Select Client Binary
CLIENT_BIN="mysql"
if command -v mariadb >/dev/null 2>&1; then
    CLIENT_BIN="mariadb"
elif ! command -v mysql >/dev/null 2>&1; then
    echo "[ERROR] Neither mariadb nor mysql client was found in PATH." >&2
    exit 1
fi

echo "[INFO] Verifying backup archive integrity..."
if [[ "${BACKUP_FILE}" == *.gz ]]; then
    if ! gzip -t "${BACKUP_FILE}" 2>/dev/null; then
        echo "[CRITICAL ERROR] Gzip archive corruption detected." >&2
        exit 1
    fi
fi

echo "[INFO] Restoring '${BACKUP_FILE}' into '${DB_NAME}' on ${DB_HOST}:${DB_PORT}..."

# Execute Restoration
if [[ "${BACKUP_FILE}" == *.gz ]]; then
    gunzip -c "${BACKUP_FILE}" | MYSQL_PWD="${DB_PASSWORD}" "${CLIENT_BIN}" \
        --host="${DB_HOST}" \
        --port="${DB_PORT}" \
        --user="${DB_USER}" \
        --default-character-set=utf8mb4 \
        --max-allowed-packet=512M \
        "${DB_NAME}"
else
    MYSQL_PWD="${DB_PASSWORD}" "${CLIENT_BIN}" \
        --host="${DB_HOST}" \
        --port="${DB_PORT}" \
        --user="${DB_USER}" \
        --default-character-set=utf8mb4 \
        --max-allowed-packet=512M \
        "${DB_NAME}" < "${BACKUP_FILE}"
fi

# Verification Post-Restore
TABLE_COUNT=$(MYSQL_PWD="${DB_PASSWORD}" "${CLIENT_BIN}" \
    --host="${DB_HOST}" \
    --port="${DB_PORT}" \
    --user="${DB_USER}" \
    --silent --skip-column-names \
    -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${DB_NAME}';")

echo "[SUCCESS] Database restoration complete. Discovered ${TABLE_COUNT} tables in '${DB_NAME}'."

if [ "${TABLE_COUNT}" -lt 50 ]; then
    echo "[WARNING] Table count (${TABLE_COUNT}) is lower than expected for Sparky LMS." >&2
fi

exit 0
