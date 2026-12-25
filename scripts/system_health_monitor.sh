#!/bin/bash

# System Health Monitoring Script

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
PROCESS_THRESHOLD=300

LOG_FILE="system_health.log"

echo "======================================"
echo "       SYSTEM HEALTH REPORT"
echo "======================================"
echo "Date: $(date)"
echo

# CPU usage
CPU_USAGE=$(vmstat 1 2 | awk 'END {print 100-$NF}')

# Memory usage
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')

# Disk usage
DISK_USAGE=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')

# Running processes
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

echo "CPU Usage:       ${CPU_USAGE}%"
echo "Memory Usage:    ${MEMORY_USAGE}%"
echo "Disk Usage:      ${DISK_USAGE}%"
echo "Running Processes: ${PROCESS_COUNT}"
echo

# Alert checking
check_threshold() {
    NAME=$1
    VALUE=$2
    THRESHOLD=$3

    if (( VALUE > THRESHOLD )); then
        MESSAGE="ALERT: $NAME is above threshold! Current: ${VALUE}, Threshold: ${THRESHOLD}"
        echo "$MESSAGE"
        echo "$(date) - $MESSAGE" >> "$LOG_FILE"
    else
        echo "OK: $NAME is within limits."
    fi
}

check_threshold "CPU" "$CPU_USAGE" "$CPU_THRESHOLD"
check_threshold "Memory" "$MEMORY_USAGE" "$MEMORY_THRESHOLD"
check_threshold "Disk" "$DISK_USAGE" "$DISK_THRESHOLD"
check_threshold "Process count" "$PROCESS_COUNT" "$PROCESS_THRESHOLD"

echo
echo "Health check completed."
echo "Alert log: $LOG_FILE"
