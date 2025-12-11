#!/usr/bin/env bash
# Generate a quick system report

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

REPORT_DIR="./reports"
LOG_DIR="./logs"
LOG_FILE="$LOG_DIR/actions.log"

mkdir -p "$REPORT_DIR" "$LOG_DIR"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

FILE="$REPORT_DIR/sys_report_$(date +%F_%H-%M-%S).txt"

log "Generating system report at $FILE"

{
  echo "System Report - $(date)"
  echo
  echo "Users (UID >= 1000):"
  awk -F: '$3 >= 1000 {print $1}' /etc/passwd
  echo

  echo "Groups:"
  cut -d: -f1 /etc/group
  echo

  echo "/project_data status:"
  if [[ -d /project_data ]]; then
    ls -lR /project_data
  else
    echo "/project_data does not exist"
  fi
  echo

  echo "Disk Usage:"
  df -h
  echo

  echo "Top 5 Processes (by memory):"
  ps aux --sort=-%mem | head -6
} > "$FILE"

log "Report created at $FILE"
