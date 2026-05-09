#!/bin/zsh

# 1. Variables and Environment
# $HOME is a system variable that points to /Users/yourname
SOURCE="$HOME/Documents"
DESTINATION="$HOME/Desktop/Backups"

# $(date +%Y-%m-%d) runs the date command and puts the result here.
DATE=$(date +%Y-%m-%d)

# 2. Preparation
# mkdir -p creates the folder only if it doesn't exist.
mkdir -p "$DESTINATION"

echo "Starting backup of $SOURCE..."

# 3. Compression (tar)
# -c: create, -z: compress (gzip), -f: file name
tar -czf "$DESTINATION/backup_$DATE.tar.gz" "$SOURCE" 2>/dev/null

echo "Backup completed: $DESTINATION/backup_$DATE.tar.gz"
