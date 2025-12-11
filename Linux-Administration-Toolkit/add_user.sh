#!/usr/bin/env bash
# Append a new user entry to users.csv with minimal validation

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

CSV_FILE="users.csv"
LOG_DIR="./logs"
LOG_FILE="$LOG_DIR/actions.log"

mkdir -p "$LOG_DIR"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

# Ensure CSV exists with header
if [[ ! -f "$CSV_FILE" ]]; then
  echo "username,group,fullname" > "$CSV_FILE"
fi

read -p "Enter username: " username
read -p "Enter primary group: " group
read -p "Enter full name: " fullname

if [[ -z "$username" || -z "$group" || -z "$fullname" ]]; then
  echo "All fields are required. Aborting."
  exit 1
fi

# Prevent duplicate usernames
if grep -qi "^${username}," "$CSV_FILE"; then
  echo "User '$username' already exists in $CSV_FILE"
  exit 1
fi

echo "${username},${group},${fullname}" >> "$CSV_FILE"
log "Added CSV entry: ${username},${group},${fullname}"

echo "Added entry to $CSV_FILE"
