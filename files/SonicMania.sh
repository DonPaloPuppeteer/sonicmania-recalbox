#!/bin/bash
# Lanzador para la pestana Ports de Recalbox
BASE="$(cd "$(dirname "$0")" && pwd)/SonicMania"
cd "$BASE" || exit 1

case "$(uname -m)" in
  aarch64|arm64) A=aarch64 ;;
  armv7l|armv6l|armhf) A=armhf ;;
  *) echo "Arquitectura no soportada: $(uname -m)"; sleep 8; exit 1 ;;
esac

if [ ! -f Data.rsdk ]; then
  echo "Falta Data.rsdk en $BASE (copialo de tu copia legal de Sonic Mania)."
  sleep 10; exit 1
fi

# Copia los binarios de tu arquitectura a la carpeta del juego (funciona tambien en exFAT)
if [ ! -f ".arch_$A" ]; then
  rm -f .arch_*
  cp -f "$A/RSDKv5U" "$A/Game.so" "$A/libGame.so" .
  rm -rf lib; cp -r "$A/lib" lib
  touch ".arch_$A"
fi
chmod +x RSDKv5U

export LD_LIBRARY_PATH="$BASE/lib:$LD_LIBRARY_PATH"
exec ./RSDKv5U >> log.txt 2>&1
