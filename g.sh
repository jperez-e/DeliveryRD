#!/usr/bin/env bash
# Ejecuta el Godot portátil sobre el proyecto con límite de tiempo (LIM segundos). Uso: ./g.sh [argumentos]
cd "$(dirname "$0")"; exec timeout "${LIM:-120}" toolchain/godot/Godot_v4.7.2-stable_win64_console.exe --path game "$@"
