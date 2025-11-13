#!/bin/bash

# Configuration
SOURCE_DIR="/var/www"
DEST_SERVER="root@remote_ip_adress"
DEST_PATH="/var/www/backup/path"
LOG_FILE="/var/log/backup_transfer.log"
FOLDER_LIST="/var/backup_folders.txt"   # File containing folder names (one per line)

echo "========== Backup started at $(date) ==========" >> "$LOG_FILE"

# Read folder names from the file
if [ ! -f "$FOLDER_LIST" ]; then
    echo "[$(date)] ❌ Folder list file not found: $FOLDER_LIST" | tee -a "$LOG_FILE"
    exit 1
fi

while IFS= read -r folder || [ -n "$folder" ]; do
    # Skip empty lines or commented lines
    [[ -z "$folder" || "$folder" =~ ^# ]] && continue

    FOLDER_PATH="$SOURCE_DIR/$folder"
    TAR_FILE="/tmp/${folder}_$(date +%Y%m%d_%H%M%S).tar.gz"

    if [ -d "$FOLDER_PATH" ]; then
        echo "[$(date)] Creating archive for: $folder" | tee -a "$LOG_FILE"

        # Create tar.gz archive (includes hidden files/folders)
        tar -czf "$TAR_FILE" -C "$SOURCE_DIR" "$folder" > /dev/null 2>&1

        if [ $? -eq 0 ]; then
            echo "[$(date)] Archive created: $TAR_FILE" | tee -a "$LOG_FILE"

            # Transfer via SCP
            echo "[$(date)] Transferring $TAR_FILE to $DEST_SERVER:$DEST_PATH" | tee -a "$LOG_FILE"
            scp "$TAR_FILE" "$DEST_SERVER:$DEST_PATH" >> "$LOG_FILE" 2>&1

            if [ $? -eq 0 ]; then
                echo "[$(date)] ✅ Transfer successful for $folder" | tee -a "$LOG_FILE"
            else
                echo "[$(date)] ❌ Transfer failed for $folder" | tee -a "$LOG_FILE"
            fi
        else
            echo "[$(date)] ❌ Failed to create archive for $folder" | tee -a "$LOG_FILE"
        fi

        # Clean up local archive
        rm -f "$TAR_FILE"
        echo "[$(date)] Cleaned up local archive file" | tee -a "$LOG_FILE"

    else
        echo "[$(date)] ❌ Folder not found: $FOLDER_PATH" | tee -a "$LOG_FILE"
    fi

    echo "-----------------------------------------------" >> "$LOG_FILE"
done < "$FOLDER_LIST"

echo "========== Backup completed at $(date) ==========" >> "$LOG_FILE"
