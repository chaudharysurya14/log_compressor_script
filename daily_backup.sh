#!/bin/bash

########################################
# DIRECTORIES
########################################

CLICKHOUSE_DATA="/var/lib/clickhouse"
CLICKHOUSE_LOGS="/var/log/clickhouse-server"

BACKUP_BASE="/backup/clickhouse"
ARCHIVE_DIR="$BACKUP_BASE/archives"

########################################
# DATE
########################################

TODAY_DATE=$(date +%F)

########################################
# ARCHIVE FILE
########################################

ARCHIVE_FILE="$ARCHIVE_DIR/clickhouse_backup_$TODAY_DATE.tar.gz"

########################################
# CREATE REQUIRED DIRS
########################################

mkdir -p "$ARCHIVE_DIR"

########################################
# START BACKUP
########################################

if [ -d "$CLICKHOUSE_DATA" ]; then
  echo "Starting daily ClickHouse backup for $TODAY_DATE"

  tar -czf "$ARCHIVE_FILE" \
    --transform "s|^|clickhouse_$TODAY_DATE/data/|" \
    "$CLICKHOUSE_DATA" \
    --transform "s|^|clickhouse_$TODAY_DATE/logs/|" \
    "$CLICKHOUSE_LOGS"

  if [ $? -ne 0 ]; then
    echo "❌ Backup failed"
    exit 1
  fi

  echo "✅ Backup created: $ARCHIVE_FILE"
else
  echo "❌ ClickHouse data directory not found"
  exit 1
fi

########################################
# RETENTION POLICY (7 DAYS)
########################################

# Delete backups older than 7 days
find "$ARCHIVE_DIR" -type f -name "clickhouse_backup_*.tar.gz" -mtime +7 -exec rm -f {} \;

echo "🧹 Backups older than 7 days removed"
