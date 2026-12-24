#!/usr/bin/env bash
cd "$(dirname "$0")"; LIM=100 ./g.sh --resolution 1280x720 res://tools/shot.tscn -- "$@" > shot.log 2>&1; grep -E 'SCRIPT|draws|res://.*gd' shot.log | head -20
