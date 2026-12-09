#!/bin/bash
# toolkit.sh - Menu to run all tools
DIR="$(cd "$(dirname "$0")" && pwd)"
while true; do
    echo
    echo "===== Linux SysAdmin Toolkit ====="
    echo "1) System health check"
    echo "2) Network check"
    echo "3) Analyze a log file"
    echo "4) Backup a directory"
    echo "5) Exit"
    read -rp "Choose an option [1-5]: " CHOICE
    case "$CHOICE" in
        1) bash "$DIR/scripts/health_check.sh" ;;
        2) read -rp "Host to test [google.com]: " H; bash "$DIR/scripts/network_check.sh" "${H:-google.com}" ;;
        3) read -rp "Log file path [sample/access.log]: " L; bash "$DIR/scripts/log_analyzer.sh" "${L:-$DIR/sample/access.log}" ;;
        4) read -rp "Source directory: " S; read -rp "Backup directory: " B; bash "$DIR/scripts/backup.sh" "$S" "$B" ;;
        5) echo "Bye!"; exit 0 ;;
        *) echo "Invalid option." ;;
    esac
done
