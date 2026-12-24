#!/usr/bin/env bash
mem=$(free | awk '/Mem/ {printf("%.0f", $3/$2 * 100)}')
echo " $mem%"
