#!/usr/bin/env bash
# Ejecuta todas las pruebas automáticas sobre el juego real. Uso: ./probar.sh  (unos 8 minutos)
cd "$(dirname "$0")"; mkdir -p builds; R=builds/pruebas.txt; : > $R; bad=0
run() { echo "== $1" | tee -a $R; shift; LIM=600 "$@" > prueba.log 2>&1; local c=$?; grep -E '^#|  ok  |FALLO|RESULTADO|entrega [0-9]|FIN|SCRIPT ERROR' prueba.log >> $R; grep -E 'FALLO|RESULTADO|SCRIPT ERROR|FIN' prueba.log; if [ $c -ne 0 ] || grep -qE 'FALLO|SCRIPT ERROR' prueba.log; then bad=1; echo "   ^ revisar (salida $c)"; fi; }
echo "== Compilación" | tee -a $R; ./chk.sh | tee -a $R | tail -1; grep -q 'fallos=0' $R || bad=1
run "Sistemas" ./g.sh --headless --fixed-fps 60 res://tests/systems.tscn
run "Piloto automático: 8 entregas" ./g.sh --headless --fixed-fps 60 res://tests/play.tscn -- 8
run "Flujo de escenas" ./g.sh --position 6000,3000 --resolution 960x432 res://tests/flow.tscn
for s in 5 21; do SEMILLA=$s run "Azar en la interfaz, semilla $s" ./g.sh --headless --fixed-fps 60 res://tests/fuzz.tscn; done
[ $bad = 0 ] && echo "TODO BIEN" | tee -a $R || echo "HAY FALLOS" | tee -a $R; exit $bad
