#!/bin/bash
# user_manager.sh - Create users/groups and set up a shared project directory
# Usage:
#   ./user_manager.sh [--dry-run] add-user <username> <group>
#   ./user_manager.sh [--dry-run] shared-dir <directory> <group>
# Syllabus: user & group management, permissions (chmod/chown/chgrp), sudo, functions
# Note: real changes need root (sudo). Use --dry-run to only preview commands.

set -euo pipefail

DRY_RUN=0
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=1
    shift
fi

ACTION="${1:-}"
ARG1="${2:-}"
ARG2="${3:-}"

run() {
    if [[ $DRY_RUN -eq 1 ]]; then
        echo "[DRY-RUN] $*"
    else
        "$@"
    fi
}

usage() {
    echo "Usage: $0 [--dry-run] add-user <username> <group>"
    echo "       $0 [--dry-run] shared-dir <directory> <group>"
    exit 1
}

[[ -z "$ACTION" || -z "$ARG1" || -z "$ARG2" ]] && usage

if [[ $DRY_RUN -eq 0 && $EUID -ne 0 ]]; then
    echo "Error: run with sudo, or use --dry-run to preview."
    exit 1
fi

ensure_group() {
    if getent group "$1" > /dev/null; then
        echo "Group '$1' already exists."
    else
        run groupadd "$1"
    fi
}

case "$ACTION" in
    add-user)
        ensure_group "$ARG2"
        if id "$ARG1" &> /dev/null; then
            echo "User '$ARG1' already exists. Adding to group '$ARG2'."
            run usermod -aG "$ARG2" "$ARG1"
        else
            run useradd -m -s /bin/bash -G "$ARG2" "$ARG1"
        fi
        echo "Done: user '$ARG1' is in group '$ARG2'."
        ;;
    shared-dir)
        ensure_group "$ARG2"
        run mkdir -p "$ARG1"
        run chgrp "$ARG2" "$ARG1"
        # 2 = setgid (new files inherit the group), 770 = owner+group full access, others none
        run chmod 2770 "$ARG1"
        echo "Done: '$ARG1' is shared with group '$ARG2' (chmod 2770)."
        ;;
    *)
        usage
        ;;
esac
