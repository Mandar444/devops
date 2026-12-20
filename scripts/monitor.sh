#!/bin/bash

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOG_DIR="$PROJECT_DIR/logs"
LOG_FILE="$LOG_DIR/monitor.log"

mkdir -p "$LOG_DIR"

# Display output and save it to the log file
exec > >(tee -a "$LOG_FILE") 2>&1

echo "===== DevOps System Monitor ====="
echo "Date: $(date)"
echo ""

# DISK MONITORING
echo "Disk Usage:"
df -h /

DISK=$(df / | awk 'NR==2 {print $5}' | tr -d '%')

if [ "$DISK" -gt 80 ]; then
    echo "WARNING: High disk usage!"
fi

echo ""

# MEMORY MONITORING
echo "Memory Usage:"
free -h

MEM=$(free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}')

if [ "$MEM" -gt 80 ]; then
    echo "WARNING: High memory usage!"
fi

echo ""

# CPU MONITORING
echo "CPU Usage:"

read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat

IDLE1=$((idle + iowait))
TOTAL1=$((user + nice + system + idle + iowait + irq + softirq + steal))

sleep 1

read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat

IDLE2=$((idle + iowait))
TOTAL2=$((user + nice + system + idle + iowait + irq + softirq + steal))

TOTAL_DIFF=$((TOTAL2 - TOTAL1))
IDLE_DIFF=$((IDLE2 - IDLE1))

if [ "$TOTAL_DIFF" -gt 0 ]; then
    CPU=$(awk -v total="$TOTAL_DIFF" -v idle="$IDLE_DIFF" \
        'BEGIN {printf "%.0f", (total-idle)*100/total}')
else
    CPU=0
fi

echo "CPU Usage: ${CPU}%"

if [ "$CPU" -gt 80 ]; then
    echo "WARNING: High CPU usage!"
fi

echo ""

# APPLICATION HEALTH
echo "Application Health:"

if curl -fsS http://127.0.0.1:5000/health; then
    echo ""
else
    echo "WARNING: Application is unhealthy!"
fi

echo ""
echo "================================="
echo ""
