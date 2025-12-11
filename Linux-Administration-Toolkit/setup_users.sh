#!/usr/bin/env bash
# Provision users and project workspaces from a CSV file
# Usage: sudo ./setup_users.sh [users.csv]

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

CSV_FILE=${1:-users.csv}
PROJECT_ROOT="/project_data"
LOG_DIR="./logs"
LOG_FILE="$LOG_DIR/actions.log"

mkdir -p "$LOG_DIR" "$PROJECT_ROOT"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

trim_field() {
  # Trim leading/trailing whitespace without collapsing inner spaces
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  echo "$value"
}

if [[ $EUID -ne 0 ]]; then
  echo "This script must be run with sudo/root." >&2
  exit 1
fi

if [[ ! -f "$CSV_FILE" ]]; then
  echo "CSV file not found: $CSV_FILE" >&2
  exit 1
fi

log "Starting user setup from $CSV_FILE"

while IFS=',' read -r raw_user raw_group raw_fullname; do
  user=$(trim_field "$raw_user")
  group=$(trim_field "$raw_group")
  fullname=$(trim_field "$raw_fullname")

  if [[ -z "$user" || $user == username || ${user:0:1} == "#" ]]; then
    continue
  fi

  if [[ -z "$group" || -z "$fullname" ]]; then
    log "Skipping incomplete row for user '$user'"
    continue
  fi

  if ! getent group "$group" > /dev/null; then
    groupadd "$group"
    log "Group created: $group"
  else
    log "Group exists: $group"
  fi

  if ! id "$user" > /dev/null 2>&1; then
    useradd -m -d "/home/$user" -s /bin/bash -c "$fullname" -g "$group" "$user"
    log "User created: $user (group: $group)"
  else
    current_group=$(id -gn "$user")
    if [[ "$current_group" != "$group" ]]; then
      usermod -g "$group" "$user"
      log "Updated primary group for $user to $group"
    fi

    current_gecos=$(getent passwd "$user" | cut -d: -f5)
    if [[ "$current_gecos" != "$fullname" ]]; then
      usermod -c "$fullname" "$user"
      log "Updated full name for $user"
    fi
  fi

  user_home=$(getent passwd "$user" | cut -d: -f6)
  if [[ -n "$user_home" && ! -d "$user_home" ]]; then
    install -d -m 750 -o "$user" -g "$group" "$user_home"
    log "Created missing home directory for $user at $user_home"
  fi

  group_dir="$PROJECT_ROOT/$group"
  workspace="$group_dir/${user}_workspace"

  install -d -m 770 -o root -g "$group" "$group_dir"
  install -d -m 770 -o "$user" -g "$group" "$workspace"

  log "Ready: $user in $group (workspace: $workspace)"
done < "$CSV_FILE"

log "User setup complete"
