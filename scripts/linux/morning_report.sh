#!/usr/bin/env bash
set -euo pipefail

HOSTNAME_VAL=$(hostname)
UPTIME_VAL=$(uptime -p)
LOAD_1M=$(awk '{print $1}' /proc/loadavg)
CORES=$(nproc)
CPU_PCT=$(awk -v l="$LOAD_1M" -v c="$CORES" 'BEGIN { printf "%.0f", (l/c)*100 }')
MEM_PCT=$(free -m | awk '/Mem:/ { printf "%.0f", ($3/$2)*100 }')
DISK_PCT=$(df -h / | awk 'NR==2 { gsub("%",""); print $5 }')

grade_metric() {
  local val=$1
  if [ "$val" -lt 60 ]; then echo "A"
  elif [ "$val" -lt 75 ]; then echo "B"
  elif [ "$val" -le 85 ]; then echo "C"
  else echo "F"
  fi
}

CPU_GRADE=$(grade_metric "$CPU_PCT")
MEM_GRADE=$(grade_metric "$MEM_PCT")
DISK_GRADE=$(grade_metric "$DISK_PCT")

HAS_F="false"
if [[ "$CPU_GRADE" == "F" || "$MEM_GRADE" == "F" || "$DISK_GRADE" == "F" ]]; then
  HAS_F="true"
fi
echo "HAS_F=${HAS_F}" > grade_status.env

FREE_OUT=$(free -m)
DF_OUT=$(df -h)
TOP_PROCS=$(ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6)
DOCKER_PS=$(docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null || echo "Docker not running")
OPEN_PORTS=$(ss -tulpn)

cat <<HTML > report.html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Fuchka Express — Morning Health Report</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 24px; background: #f8f9fa; color: #222; }
    h1 { color: #c0392b; margin-bottom: 4px; }
    .meta { color: #555; margin-bottom: 20px; }
    table { border-collapse: collapse; width: 100%; margin-bottom: 20px; background: #fff; }
    th, td { border: 1px solid #ddd; padding: 10px; text-align: left; }
    th { background: #2c3e50; color: #fff; }
    .grade-A { background: #d4edda; color: #155724; font-weight: bold; }
    .grade-B { background: #d1ecf1; color: #0c5460; font-weight: bold; }
    .grade-C { background: #fff3cd; color: #856404; font-weight: bold; }
    .grade-F { background: #f8d7da; color: #721c24; font-weight: bold; }
    pre { background: #1e1e1e; color: #eaeaea; padding: 12px; border-radius: 6px; overflow-x: auto; }
  </style>
</head>
<body>
  <h1>Fuchka Express — Morning Health Report Card</h1>
  <p class="meta"><strong>Host:</strong> ${HOSTNAME_VAL} | <strong>Uptime:</strong> ${UPTIME_VAL} | <strong>Generated:</strong> $(date)</p>
  <table>
    <tr><th>Metric</th><th>Current Usage</th><th>Grade</th></tr>
    <tr><td>CPU Load (1m: ${LOAD_1M} / ${CORES} cores)</td><td>${CPU_PCT}%</td><td class="grade-${CPU_GRADE}">${CPU_GRADE}</td></tr>
    <tr><td>Memory Utilization</td><td>${MEM_PCT}%</td><td class="grade-${MEM_GRADE}">${MEM_GRADE}</td></tr>
    <tr><td>Root Disk Utilization (/)</td><td>${DISK_PCT}%</td><td class="grade-${DISK_GRADE}">${DISK_GRADE}</td></tr>
  </table>
  <h3>Memory (free -m)</h3><pre>${FREE_OUT}</pre>
  <h3>Disk (df -h)</h3><pre>${DF_OUT}</pre>
  <h3>Top 5 Processes by CPU</h3><pre>${TOP_PROCS}</pre>
  <h3>Running Containers (docker ps)</h3><pre>${DOCKER_PS}</pre>
  <h3>Open Listening Ports (ss -tulpn)</h3><pre>${OPEN_PORTS}</pre>
</body>
</html>
HTML
