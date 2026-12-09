#!/bin/bash
# log_analyzer.sh - Summarise a web server access log
# Usage: ./log_analyzer.sh <logfile> [top_n]
# Syllabus: text processing (grep, cut, sort, uniq, awk, wc), pipes, redirection

set -euo pipefail

LOG="${1:-}"
TOP="${2:-5}"

if [[ -z "$LOG" ]]; then
    echo "Usage: $0 <logfile> [top_n]"
    exit 1
fi
[[ -f "$LOG" ]] || { echo "Error: '$LOG' not found."; exit 1; }

echo "===== LOG REPORT: $LOG ====="
echo "Total requests : $(wc -l < "$LOG")"
echo "Unique IPs     : $(cut -d' ' -f1 "$LOG" | sort -u | wc -l)"
echo "Error (4xx/5xx): $(awk '$9 ~ /^[45]/' "$LOG" | wc -l)"
echo
echo "--- Top $TOP IP addresses ---"
cut -d' ' -f1 "$LOG" | sort | uniq -c | sort -rn | head -n "$TOP"
echo
echo "--- Top $TOP requested URLs ---"
awk '{print $7}' "$LOG" | sort | uniq -c | sort -rn | head -n "$TOP"
echo
echo "--- HTTP status code summary ---"
awk '{print $9}' "$LOG" | sort | uniq -c | sort -rn
echo
echo "--- Last 3 errors (4xx/5xx) ---"
awk '$9 ~ /^[45]/' "$LOG" | tail -n 3
