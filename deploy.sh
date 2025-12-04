#!/bin/bash

# VM Health Analysis Script
# Analyzes CPU, Memory, and Disk Space utilization
# Thresholds: Less than 60% = Healthy, More than 60% = Not Healthy
# Usage: ./deploy.sh [explain]

EXPLAIN_FLAG="$1"

# Function to get CPU utilization percentage
get_cpu_utilization() {
    # Get CPU usage over 1 second interval
    top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | cut -d'.' -f1
}

# Function to get Memory utilization percentage
get_memory_utilization() {
    # Get memory usage from /proc/meminfo
    free | grep Mem | awk '{printf("%.0f", ($3 / $2) * 100)}'
}

# Function to get Disk utilization percentage
get_disk_utilization() {
    # Get disk usage of root filesystem
    df / | tail -1 | awk '{print $5}' | cut -d'%' -f1
}

# Function to determine health status
determine_health() {
    local cpu=$1
    local memory=$2
    local disk=$3
    
    if [[ $cpu -lt 60 && $memory -lt 60 && $disk -lt 60 ]]; then
        echo "HEALTHY"
        return 0
    else
        echo "NOT HEALTHY"
        return 1
    fi
}

# Main execution
echo "=== VM Health Analysis ==="

# Get current utilization metrics
CPU_USAGE=$(get_cpu_utilization)
MEMORY_USAGE=$(get_memory_utilization)
DISK_USAGE=$(get_disk_utilization)

# Determine health status
HEALTH_STATUS=$(determine_health "$CPU_USAGE" "$MEMORY_USAGE" "$DISK_USAGE")

# Print health status
echo "Health Status: $HEALTH_STATUS"

# If explain flag is provided, print detailed explanation
if [[ "$EXPLAIN_FLAG" == "explain" ]]; then
    echo ""
    echo "=== Detailed Analysis ==="
    echo "CPU Utilization: ${CPU_USAGE}%"
    echo "Memory Utilization: ${MEMORY_USAGE}%"
    echo "Disk Utilization: ${DISK_USAGE}%"
    echo ""
    
    # Provide detailed explanation
    if [[ $CPU_USAGE -ge 60 ]]; then
        echo "⚠ WARNING: CPU utilization is at ${CPU_USAGE}% (>= 60%)"
    else
        echo "✓ CPU utilization is healthy at ${CPU_USAGE}% (< 60%)"
    fi
    
    if [[ $MEMORY_USAGE -ge 60 ]]; then
        echo "⚠ WARNING: Memory utilization is at ${MEMORY_USAGE}% (>= 60%)"
    else
        echo "✓ Memory utilization is healthy at ${MEMORY_USAGE}% (< 60%)"
    fi
    
    if [[ $DISK_USAGE -ge 60 ]]; then
        echo "⚠ WARNING: Disk utilization is at ${DISK_USAGE}% (>= 60%)"
    else
        echo "✓ Disk utilization is healthy at ${DISK_USAGE}% (< 60%)"
    fi
fi
