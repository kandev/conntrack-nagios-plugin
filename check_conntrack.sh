#!/bin/bash

# Nagios/NRPE check for Linux conntrack table utilization.
WARNING=80
CRITICAL=90
COUNT_FILE=/proc/sys/net/netfilter/nf_conntrack_count
MAX_FILE=/proc/sys/net/netfilter/nf_conntrack_max

# Thresholds are whole percentages, inclusive.
while getopts ":w:c:h" opt; do
    case "$opt" in
        w) WARNING=$OPTARG ;;
        c) CRITICAL=$OPTARG ;;
        h)
            echo "Usage: $0 [-w WARNING] [-c CRITICAL]"
            echo "Defaults: -w 80 -c 90; require 0 <= WARNING < CRITICAL <= 100."
            exit 0
            ;;
        :)
            echo "CONNTRACK UNKNOWN - Option -$OPTARG requires a value"
            exit 3
            ;;
        \?)
            echo "CONNTRACK UNKNOWN - Unknown option -$OPTARG"
            exit 3
            ;;
    esac
done
shift "$((OPTIND - 1))"

if (( $# != 0 )); then
    echo "CONNTRACK UNKNOWN - Unexpected positional arguments"
    exit 3
fi

if [[ ! $WARNING =~ ^(0|[1-9][0-9]?|100)$ || ! $CRITICAL =~ ^(0|[1-9][0-9]?|100)$ ]] ||
   (( WARNING >= CRITICAL )); then
    echo "CONNTRACK UNKNOWN - Thresholds must be integers: 0 <= WARNING < CRITICAL <= 100"
    exit 3
fi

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
