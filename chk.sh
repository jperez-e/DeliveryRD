#!/usr/bin/env bash
# Compila todos los scripts. Muestra solo los errores.
cd "$(dirname "$0")"
LIM=120 ./g.sh --headless --import >/dev/null 2>&1
LIM=60 ./g.sh --headless -s res://tools/check.gd > check.log 2>&1
grep -E -A1 'Parse Error|Compile Error|NO COMPILA|scripts=' check.log | grep -vE '^--|depended|:0\)' | awk '!s[$0]++' | head -${1:-40}
