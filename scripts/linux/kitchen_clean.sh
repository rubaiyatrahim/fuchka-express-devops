#!/usr/bin/env bash
set -euo pipefail

echo "=== Linux Kitchen Maintenance ==="
echo "Host: $(hostname) | User: $(whoami) | Date: $(date)"

OLD_TMP=$(find /tmp -maxdepth 1 -type f -mtime +1 2>/dev/null | wc -l)
find /tmp -maxdepth 1 -type f -mtime +1 -delete 2>/dev/null || true

LOG_DIR="/tmp/fuchka-app-logs"
mkdir -p "$LOG_DIR"
touch "$LOG_DIR/app.log"
if [ -s "$LOG_DIR/app.log" ]; then
  cp "$LOG_DIR/app.log" "$LOG_DIR/app.log.$(date +%Y%m%d%H%M%S)"
  : > "$LOG_DIR/app.log"
fi

echo "Cleaned ${OLD_TMP} old files in /tmp and rotated logs in ${LOG_DIR}."
echo "--- Disk Usage ---"
df -h /
