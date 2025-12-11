#!/usr/bin/env bash
# Archive /home with simple rotation

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

BACKUP_DIR="./backups"
LOG_DIR="./logs"
LOG_FILE="$LOG_DIR/actions.log"
RETENTION=3

mkdir -p "$BACKUP_DIR" "$LOG_DIR"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

if [[ $EUID -ne 0 ]]; then
  echo "This script must be run with sudo/root." >&2
  exit 1
fi

FILE="$BACKUP_DIR/home_backup_$(date +%F_%H-%M-%S).tar.gz"

log "Starting /home backup to $FILE"
tar -czf "$FILE" /home
log "Backup completed: $FILE"

# Rotate older archives beyond RETENTION count
backups=("$BACKUP_DIR"/home_backup_*.tar.gz)
if [[ -e ${backups[0]} ]]; then
  mapfile -t sorted < <(ls -1t "$BACKUP_DIR"/home_backup_*.tar.gz)
  if (( ${#sorted[@]} > RETENTION )); then
    to_remove=(${sorted[@]:RETENTION})
    rm -- "${to_remove[@]}"
    log "Removed old backups: ${to_remove[*]}"
  fi
fi
