#!/bin/bash
# Author: Hafiz
# Created on: 2026-12-17
# Description: This script is used to backup postgresql database

# env
set -a
source .env
set +a

# Set current date for naming the backup file
CURRENT_DATE=$(date +%F_%H-%M-%S)

# Set backup directory
BACKUP_DIR="./backups"
LOG_DIR="./logs"

mkdir -p $BACKUP_DIR $LOG_DIR

# Show log output in console and also write to log file
exec > >(tee -a "$LOG_DIR/backup.log") 2>&1

# Start backup process
echo "[$CURRENT_DATE] Starting backup process..." | tee -a "$LOG_DIR/backup.log"
echo
docker exec postgres pg_dump -U $POSTGRES_USER -d $POSTGRES_DB > "$BACKUP_DIR/backup-$CURRENT_DATE.sql" 2>> "$LOG_DIR/backup.log"

# Error handling for backup process
if [ $? -ne 0 ]
then
    echo "[$CURRENT_DATE] Backup process failed. Check the log for details." | tee -a "$LOG_DIR/backup.log"
    exit 1
else
    echo "[$CURRENT_DATE] Backup process completed successfully." | tee -a "$LOG_DIR/backup.log"
fi
echo

# Compress backup file with gzip
echo "[$CURRENT_DATE] Compressing backup file with gzip..." | tee -a "$LOG_DIR/backup.log"
echo
gzip ${BACKUP_DIR}/backup-${CURRENT_DATE}.sql 2>> "$LOG_DIR/backup.log"

# Verify that backup file was created (last 1 day) and log result
echo "[$CURRENT_DATE] Verifying that backup file was created (last 1 day)..." | tee -a "$LOG_DIR/backup.log"
find $BACKUP_DIR/backup-$CURRENT_DATE.sql.gz -mtime -1 -type f -print >> $LOG_DIR 2>&1

# Checksum of the backup file
echo "[$CURRENT_DATE] Calculating checksum of the backup file...  " | tee -a "$LOG_DIR/backup.log"
echo
CHECKSUM=$(sha256sum ${BACKUP_DIR}/backup-${CURRENT_DATE}.sql.gz | awk '{ print $1 }')

echo "[$CURRENT_DATE] Checksum: $CHECKSUM " | tee -a "$LOG_DIR/backup.log"
echo "[$CURRENT_DATE] Backup process completed successfully." | tee -a "$LOG_DIR/backup.log"

# delete the backup files older than 7 days
echo "[$CURRENT_DATE] Deleting backup files older than 7 days..." | tee -a "$LOG_DIR/backup.log"
echo
find $BACKUP_DIR -type f -name "backup-*.sql.gz" -mtime +7 -exec rm {} \; 2>> "$LOG_DIR/backup.log"
echo "[$CURRENT_DATE] Backup files older than 7 days deleted successfully." | tee -a "$LOG_DIR/backup.log"