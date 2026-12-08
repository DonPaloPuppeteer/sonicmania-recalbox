#!/bin/bash
# Sonic Mania (RSDKv5). Se ejecuta desde /tmp porque /recalbox/share no permite ejecutar binarios.
BASE="$(cd "$(dirname "$0")" && pwd)/SonicMania"
RUN=/tmp/sm
case "$(uname -m)" in
  armv7l|armv6l|armhf) A=armhf ;;
  aarch64|arm64) A=aarch64 ;;
  *) echo "Arquitectura no soportada: $(uname -m)"; sleep 8; exit 1 ;;
esac
if [ ! -f "$BASE/Data.rsdk" ]; then
  echo "Falta Data.rsdk en $BASE"; sleep 10; exit 1
fi
mkdir -p "$BASE/saves"
rm -rf "$RUN"; mkdir -p "$RUN"
cp "$BASE/$A/RSDKv5U" "$BASE/$A/Game.so" "$BASE/$A/libGame.so" "$RUN/"
[ -f "$BASE/settings.ini" ] && cp "$BASE/settings.ini" "$RUN/"
cp "$BASE"/saves/* "$RUN/" 2>/dev/null
ln -sf "$BASE/Data.rsdk" "$RUN/Data.rsdk"
chmod +x "$RUN/RSDKv5U"
unset LD_LIBRARY_PATH
cd "$RUN" && ./RSDKv5U >> "$BASE/log.txt" 2>&1
cp "$RUN"/*.bin "$BASE/saves/" 2>/dev/null
