#!/bin/bash
# backup.sh - Compressed backup of a directory with automatic cleanup of old backups
# Usage: ./backup.sh <source_dir> <backup_dir> [keep_days]
# Syllabus: shell scripting, variables, user input, control flow, tar, find, cron

set -euo pipefail

SRC="${1:-}"
DEST="${2:-}"
KEEP_DAYS="${3:-7}"

if [[ -z "$SRC" || -z "$DEST" ]]; then
    echo "Usage: $0 <source_dir> <backup_dir> [keep_days]"
    exit 1
fi

if [[ ! -d "$SRC" ]]; then
    echo "Error: source directory '$SRC' does not exist."
    exit 1
fi

mkdir -p "$DEST"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$DEST/backup_$(basename "$SRC")_${TIMESTAMP}.tar.gz"
LOG_FILE="$DEST/backup.log"

if tar -czf "$BACKUP_FILE" -C "$(dirname "$SRC")" "$(basename "$SRC")"; then
    SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
    echo "$(date '+%F %T') SUCCESS: $BACKUP_FILE ($SIZE)" | tee -a "$LOG_FILE"
else
    echo "$(date '+%F %T') FAILED: backup of $SRC" | tee -a "$LOG_FILE"
    exit 1
fi

# Remove backups older than KEEP_DAYS
DELETED=$(find "$DEST" -name "backup_*.tar.gz" -mtime +"$KEEP_DAYS" -print -delete | wc -l)
echo "$(date '+%F %T') CLEANUP: removed $DELETED backup(s) older than $KEEP_DAYS days" | tee -a "$LOG_FILE"
