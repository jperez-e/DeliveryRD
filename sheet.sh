#!/usr/bin/env bash
cd "$(dirname "$0")"; LIM=40 ./g.sh --headless -s res://tools/sheet.gd -- "$@" 2>&1 | grep -i 'script err'
