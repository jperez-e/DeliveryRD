#!/usr/bin/env bash
# Comprueba el APK: paquete, permisos, ABI, firma, zipalign y alineación ELF de 16 KB.
cd "$(dirname "$0")"; A=builds/DeliveryRD.apk
SDK="${SDK:-$(cygpath -m "$LOCALAPPDATA")/Android/Sdk}"; BT="$SDK/build-tools/36.0.0"; export JAVA_HOME="${JDK:-C:/Program Files/Android/openjdk/jdk-21.0.8}"
ls -l $A; "$BT/aapt2.exe" dump badging $A | grep -E "^package|sdkVersion|targetSdk|permission|native-code|application-label:|feature"
echo "-- firma"; "$JAVA_HOME/bin/java" -jar "$BT/lib/apksigner.jar" verify --verbose --print-certs $A | grep -vi "warning" | head -12
echo "-- zipalign 16 KB"; "$BT/zipalign.exe" -c -P 16 4 $A && echo "correcto"
echo "-- ELF"; python -I - "$A" <<'P'
import sys,zipfile,struct
z=zipfile.ZipFile(sys.argv[1])
for n in z.namelist():
    if n.endswith('.so'):
        b=z.read(n); off=struct.unpack_from('<Q',b,32)[0]; es,ec=struct.unpack_from('<HH',b,54); al=[struct.unpack_from('<Q',b,off+i*es+48)[0] for i in range(ec) if struct.unpack_from('<I',b,off+i*es)[0]==1]
        print(n,len(b)//1024,'KB, segmentos LOAD alineados a',sorted(set(al)),'OK' if min(al)>=16384 else 'MAL')
P
sha256sum $A
