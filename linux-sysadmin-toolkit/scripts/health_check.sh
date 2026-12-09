#!/bin/bash
# health_check.sh - Quick system health report with warnings
# Usage: ./health_check.sh [threshold_percent]
# Syllabus: system administration, process management, memory/disk, conditionals, functions

THRESHOLD="${1:-80}"

warn() { echo "  [WARNING] $1"; }
ok()   { echo "  [OK] $1"; }

echo "===== SYSTEM HEALTH REPORT ====="
echo "Host    : $(hostname)"
echo "Date    : $(date '+%F %T')"
echo "Uptime  : $(uptime -p 2>/dev/null || uptime)"
echo "Users   : $(who | wc -l) logged in"
echo

echo "--- CPU load (1, 5, 15 min) ---"
read -r L1 L5 L15 _ < /proc/loadavg
CORES=$(nproc)
echo "  Load: $L1 $L5 $L15  (CPU cores: $CORES)"
if awk -v l="$L1" -v c="$CORES" 'BEGIN {exit !(l > c)}'; then
    warn "Load average is higher than the number of cores"
else
    ok "CPU load is normal"
fi
echo

echo "--- Memory ---"
read -r TOTAL USED <<< "$(free -m | awk '/^Mem:/ {print $2, $3}')"
PCT=$(( USED * 100 / TOTAL ))
echo "  Used: ${USED}MB / ${TOTAL}MB (${PCT}%)"
if (( PCT >= THRESHOLD )); then warn "Memory usage above ${THRESHOLD}%"; else ok "Memory usage is fine"; fi
echo

echo "--- Disk usage ---"
df -h --output=target,pcent -x tmpfs -x devtmpfs | tail -n +2 | while read -r MOUNT USEP; do
    NUM="${USEP%\%}"
    if (( NUM >= THRESHOLD )); then
        warn "$MOUNT is ${USEP} full"
    else
        ok "$MOUNT is ${USEP} full"
    fi
done
echo

echo "--- Top 5 processes by memory ---"
ps -eo pid,user,%mem,%cpu,comm --sort=-%mem | head -n 6
