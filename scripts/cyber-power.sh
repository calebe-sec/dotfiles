#!/usr/bin/env bash
pkill -f -- '(qs|quickshell).* -c powermenu' || exec qs -c powermenu
