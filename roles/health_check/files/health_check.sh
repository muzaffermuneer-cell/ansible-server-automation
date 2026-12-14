#!/usr/bin/env bash
# health_check.sh - basic Linux health check.
# Usage: health_check.sh [disk_warn_percent] [mem_warn_percent]
# Exit codes: 0 = healthy, 1 = at least one check is over its threshold.
set -euo pipefail

disk_warn="${1:-80}"
mem_warn="${2:-90}"
status=0

echo "Host: $(hostname)  Time: $(date '+%Y-%m-%d %H:%M:%S')"
echo "Load average: $(cut -d' ' -f1-3 /proc/loadavg)"

# Disk usage per mounted filesystem
while read -r used mount; do
    used="${used%\%}"
    if [ "$used" -ge "$disk_warn" ]; then
        echo "WARNING: ${mount} is ${used}% full (limit ${disk_warn}%)"
        status=1
    else
        echo "OK: ${mount} is ${used}% full"
    fi
done < <(df --output=pcent,target -x tmpfs -x devtmpfs | tail -n +2)

# Memory usage
mem_used=$(free | awk '/^Mem:/ { printf "%d", $3 * 100 / $2 }')
if [ "$mem_used" -ge "$mem_warn" ]; then
    echo "WARNING: memory use is ${mem_used}% (limit ${mem_warn}%)"
    status=1
else
    echo "OK: memory use is ${mem_used}%"
fi

exit "$status"
