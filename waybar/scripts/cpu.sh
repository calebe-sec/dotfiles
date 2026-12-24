#!/usr/bin/env bash

read cpu user nice system idle iowait irq softirq steal guest < /proc/stat
total1=$((user + nice + system + idle + iowait + irq + softirq))
idle1=$((idle + iowait))

sleep 0.5

read cpu user nice system idle iowait irq softirq steal guest < /proc/stat
total2=$((user + nice + system + idle + iowait + irq + softirq))
idle2=$((idle + iowait))

total=$((total2 - total1))
idle=$((idle2 - idle1))

cpu_usage=$((100 * (total - idle) / total))

echo " $cpu_usage%"
