#!/bin/bash

# Configuration
ARCHIVE_DIR="/var/www/backup"      # Folder where .tar.gz files are stored
DEST_DIR="/var/www"                    # Folder where extracted content will go
ARCHIVE_LIST="/var/www/unarchive.txt"  # File containing archive names
LOG_FILE="/var/log/unpack_archives.log"

echo "========== Unarchive started at $(date) ==========" >> "$LOG_FILE"

# Check for archive list file
if [ ! -f "$ARCHIVE_LIST" ]; then
    echo "[$(date)] ❌ Archive list file not found: $ARCHIVE_LIST" | tee -a "$LOG_FILE"
    exit 1
fi

while IFS= read -r archive || [ -n "$archive" ]; do
    # Skip empty or commented lines
    [[ -z "$archive" || "$archive" =~ ^# ]] && continue

    ARCHIVE_PATH="$ARCHIVE_DIR/$archive"

    if [ -f "$ARCHIVE_PATH" ]; then
        echo "[$(date)] Extracting: $archive" | tee -a "$LOG_FILE"

        # Extract to destination directory
        tar -xzf "$ARCHIVE_PATH" -C "$DEST_DIR" >> "$LOG_FILE" 2>&1

        if [ $? -eq 0 ]; then
            echo "[$(date)] ✅ Successfully extracted: $archive" | tee -a "$LOG_FILE"
        else
            echo "[$(date)] ❌ Failed to extract: $archive" | tee -a "$LOG_FILE"
        fi
    else
        echo "[$(date)] ❌ Archive not found: $ARCHIVE_PATH" | tee -a "$LOG_FILE"
    fi

    echo "-----------------------------------------------" >> "$LOG_FILE"
done < "$ARCHIVE_LIST"

echo "========== Unarchive completed at $(date) ==========" >> "$LOG_FILE"
