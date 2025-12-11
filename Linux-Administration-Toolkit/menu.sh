#!/usr/bin/env bash
# Main menu to run toolkit options
# Always operate relative to the script location so it works when launched from elsewhere
SCRIPT_DIR="$(cd -- "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR" || exit 1

LOG_DIR="./logs"
mkdir -p "$LOG_DIR"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_DIR/actions.log"
}

echo "Linux Administration Toolkit"
echo "1) Add CSV Entry"
echo "2) Setup Users"
echo "3) System Report"
echo "4) Backup Home"
echo "5) Start Process"
echo "6) Process Status"
echo "7) Stop Process"
echo "8) Exit"
read -p "Select an option: " choice

case $choice in
  1) log "Adding CSV entry"; ./add_user.sh ;;
  2) log "Running setup users"; sudo ./setup_users.sh users.csv ;;
  3) log "Generating system report"; sudo ./sys_report.sh ;;
  4) log "Running home backup"; sudo ./backup_home.sh ;;
  5) log "Starting process"; ./processes.sh start ;;
  6) log "Checking process"; ./processes.sh status ;;
  7) log "Stopping process"; ./processes.sh stop ;;
  8) exit ;;
  *) echo "Invalid option" ;;
esac
