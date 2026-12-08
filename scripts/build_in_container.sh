#!/bin/bash
set -e
ARCH="$1"
export DEBIAN_FRONTEND=noninteractive
# Bullseye ya esta archivado: usar archive.debian.org
echo "deb http://archive.debian.org/debian bullseye main" > /etc/apt/sources.list
echo "deb http://archive.debian.org/debian-security bullseye-security main" >> /etc/apt/sources.list
echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99archive
apt-get update
apt-get install -y build-essential cmake git ca-certificates pkg-config \
  libsdl2-dev libogg-dev libvorbis-dev libtheora-dev libglew-dev libglfw3-dev zlib1g-dev libdrm-dev libgbm-dev

git clone --recursive --depth 1 --shallow-submodules \
  https://github.com/RSDKModding/Sonic-Mania-Decompilation /tmp/src
cd /tmp/src

# Backend SDL2: el mas ligero para Raspberry Pi
cmake -B build -DCMAKE_BUILD_TYPE=Release -DRETRO_SUBSYSTEM=SDL2
cmake --build build -j"$(nproc)"

OUT="/work/out/$ARCH"
mkdir -p "$OUT/lib"

ENGINE="$(find build -type f \( -name RSDKv5U -o -name RetroEngine \) | head -n1)"
GAME="$(find build -type f -name 'Game.so' | head -n1)"
if [ -z "$ENGINE" ] || [ -z "$GAME" ]; then
  echo "No encontre el ejecutable o Game.so. Contenido de build:"; find build -type f | head -100; exit 1
fi
cp "$ENGINE" "$OUT/RSDKv5U"
cp "$GAME" "$OUT/Game.so"

# Librerias que Recalbox probablemente NO trae (SDL2 y libc se usan las del sistema)
ldd "$OUT/RSDKv5U" | awk '/=>/ {print $3}' | grep -E 'libtheora|libogg|libvorbis|libGLEW|libglfw' | while read -r l; do cp -L "$l" "$OUT/lib/"; done
echo "== Dependencias de RSDKv5U =="; ldd "$OUT/RSDKv5U"
