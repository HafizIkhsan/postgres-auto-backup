#!/bin/bash
# Author: Hafiz
# Created on: 2026-12-17
# Description: This script is used to restore postgresql database from backup file

# env
set -a
source .env
set +a

# Set current date for naming the restore log file
CURRENT_DATE=$(date +%F_%H-%M-%S)

# Get latest backup data from backups directory
LATEST_BACKUP=$(ls -t ./backups/backup-*.sql.gz | head -n 1)

# Verification step to check if the backup file exists
if [ ! -f "$LATEST_BACKUP" ]; then
    echo "[$CURRENT_DATE] No backup file found to restore. Please check the backups directory
." | tee -a "./logs/restore.log"
    exit 1
fi

# Verification file sum256 checksum of the backup file
CHECKSUM=$(sha256sum "$LATEST_BACKUP" | awk '{ print $1 }')
echo "[$CURRENT_DATE] Checksum of the backup file: $CHECKSUM" | tee -a "./logs/restore.log"

# Create temp database
DB_TEMP_NAME="temp_restore_db"
docker exec postgres psql -U $POSTGRES_USER -d postgres -c "CREATE DATABASE $DB_TEMP_NAME;"
echo "[$CURRENT_DATE] Temp database created: $DB_TEMP_NAME" | tee -a "./logs/restore.log"

# Restore the backup file to the temp database
gunzip -c "$LATEST_BACKUP" | docker exec -i postgres psql -U $POSTGRES_USER -d $DB_TEMP_NAME

# Verification step to check if the restore process was successful
if [ $? -ne 0 ]; then
    echo "[$CURRENT_DATE] Restore process failed. Check the log for details." | tee -a "./logs/restore.log"
    exit 1
else
    echo "[$CURRENT_DATE] Restore process completed successfully." | tee -a "./logs/restore.log"
fi

# Cleanup: Drop the temp database after restore
docker exec postgres psql -U $POSTGRES_USER -d postgres -c "DROP DATABASE $DB_TEMP_NAME;"
