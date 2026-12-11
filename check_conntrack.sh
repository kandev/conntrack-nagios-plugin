#!/bin/bash

# Nagios/NRPE check for Linux conntrack table utilization.
WARNING=80
CRITICAL=90
COUNT_FILE=/proc/sys/net/netfilter/nf_conntrack_count
MAX_FILE=/proc/sys/net/netfilter/nf_conntrack_max

if ! read -r count 2>/dev/null < "$COUNT_FILE" ||
   ! read -r max 2>/dev/null < "$MAX_FILE"; then
    echo "CONNTRACK UNKNOWN - Cannot read conntrack counters"
    exit 3
fi

if [[ ! $count =~ ^(0|[1-9][0-9]*)$ || ! $max =~ ^[1-9][0-9]*$ ]]; then
    echo "CONNTRACK UNKNOWN - Invalid conntrack counters"
    exit 3
fi

percent=$((count * 10000 / max))
status=OK
code=0

if (( percent >= CRITICAL * 100 )); then
    status=CRITICAL
    code=2
elif (( percent >= WARNING * 100 )); then
    status=WARNING
    code=1
fi

printf -v usage '%d.%02d' "$((percent / 100))" "$((percent % 100))"

printf 'CONNTRACK %s - %d/%d connections (%s%%) | usage=%s%%;%d;%d;0;100 connections=%d;;;0;%d\n' \
    "$status" "$count" "$max" "$usage" "$usage" "$WARNING" "$CRITICAL" "$count" "$max"

exit "$code"
