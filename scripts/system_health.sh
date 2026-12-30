#!/bin/bash

THRESHOLD=80
LOG_FILE="$HOME/system_health.log"

CPU=$(LC_ALL=C top -bn2 -d 1 | grep "Cpu(s)" | tail -1 | awk '{printf "%.0f", 100-$8}')
MEMORY=$(free | awk '/Mem:/ {printf "%.0f", ($2-$7)/$2*100}')
DISK=$(df -P / | awk 'NR==2 {gsub(/%/,"",$5); print $5}')
PROCESSES=$(ps -e --no-headers | wc -l)

{
    echo "Date: $(date)"
    echo "CPU Usage: $CPU%"
    echo "Memory Usage: $MEMORY%"
    echo "Disk Usage: $DISK%"
    echo "Total Processes: $PROCESSES"

    if [ "$CPU" -gt "$THRESHOLD" ]; then
        echo "ALERT: High CPU usage"
    fi

    if [ "$MEMORY" -gt "$THRESHOLD" ]; then
        echo "ALERT: High memory usage"
    fi

    if [ "$DISK" -gt "$THRESHOLD" ]; then
        echo "ALERT: High disk usage"
    fi

    echo "Top 5 CPU-consuming processes:"
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -6

    echo "------------------------------"

} | tee -a "$LOG_FILE"
