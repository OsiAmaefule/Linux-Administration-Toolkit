#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname "$0")" && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"
LOG_FILE="$LOG_DIR/actions.log"
PIDFILE="/tmp/demo_process.pid"

mkdir -p "$LOG_DIR"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

start() {
  if [[ -f $PIDFILE ]]; then
    log "Process already running (PID $(cat "$PIDFILE"))"
  else
    while true; do echo "$(date)" >> /tmp/demo_process.log; sleep 5; done &
    echo $! > "$PIDFILE"
    log "Process started (PID $(cat "$PIDFILE"))"
  fi
}

status() {
  if [[ -f $PIDFILE ]]; then
    log "Process running with PID $(cat "$PIDFILE")"
  else
    log "Process not running"
  fi
}

stop() {
  if [[ -f $PIDFILE ]]; then
    kill "$(cat "$PIDFILE")" 2>/dev/null || true
    rm "$PIDFILE"
    log "Process stopped"
  else
    log "No process to stop"
  fi
}

case "${1:-}" in
  start) start ;;
  status) status ;;
  stop) stop ;;
  *) echo "Usage: $0 {start|status|stop}" ;;
esac
