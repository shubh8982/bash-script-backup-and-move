# 🗜️ Backup and Restore Automation (Bash Scripts)

This repository contains two Bash scripts to **automate backup, transfer, and restoration** of project folders between servers.

## 📦 Overview

1. **`backup_and_transfer.sh`**
   - Archives project folders from `/var/www/`
   - Transfers each archive to a remote server via `scp`
   - Logs success or failure for each folder

2. **`unpack_archives.sh`**
   - Runs on the remote server
   - Reads a list of `.tar.gz` archives from a text file
   - Extracts them one by one to the target directory
   - Logs every action for easy tracking

---

## ⚙️ 1️⃣ Backup and Transfer Script

### 📍 Location
`backup_and_transfer.sh`

### 🧾 Description
Sequentially:
1. Creates a compressed `.tar.gz` file for each folder listed in a text file  
2. Transfers it to a remote server using `scp`  
3. Logs every success or failure  
4. Deletes the local archive after transfer  

### 🧠 Includes
- Hidden files (`.env`, `.git`, `.htaccess`, etc.)  
- Recursive folder compression  
- Sequential SCP transfer  
- Centralized logging (`/var/log/backup_transfer.log`)

### 📝 Configuration Example

```bash
SOURCE_DIR="/var/www"
DEST_SERVER="user@remote_server_ip"
DEST_PATH="/remote/backup/path"
LOG_FILE="/var/log/backup_transfer.log"
FOLDER_LIST="/var/www/folders.txt"
