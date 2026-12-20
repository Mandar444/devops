#!/bin/bash

echo "===== DevOps System Monitor ====="
echo "Date: $(date)"

echo ""
echo "Disk Usage:"
df -h /

DISK=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
if [ "$DISK" -gt 80 ]; then
    echo "WARNING: High disk usage!"
fi

echo ""
echo "Memory Usage:"
free -h

MEM=$(free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}')
if [ "$MEM" -gt 80 ]; then
    echo "WARNING: High memory usage!"
fi

echo ""
echo "CPU Usage:"
top -bn1 | grep "Cpu(s)"

echo ""
echo "Application Health:"
if curl -fsS http://127.0.0.1:5000/health; then
    echo ""
else
    echo "WARNING: Application is unhealthy!"
fi

echo ""
echo "================================="
