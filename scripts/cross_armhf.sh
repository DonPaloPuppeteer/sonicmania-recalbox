#!/bin/bash
# Compilacion cruzada armhf (32 bits) desde x86, sin emulacion. Para Pi con armv7l.
set -e
export DEBIAN_FRONTEND=noninteractive
echo "deb http://archive.debian.org/debian bullseye main" > /etc/apt/sources.list
echo "deb http://archive.debian.org/debian-security bullseye-security main" >> /etc/apt/sources.list
echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99archive
dpkg --add-architecture armhf
apt-get update
apt-get install -y --no-install-recommends build-essential cmake git ca-certificates pkg-config \
  crossbuild-essential-armhf \
  libsdl2-dev:armhf libogg-dev:armhf libvorbis-dev:armhf libtheora-dev:armhf \
  libdrm-dev:armhf libgbm-dev:armhf zlib1g-dev:armhf

git clone --recursive --depth 1 --shallow-submodules \
  https://github.com/RSDKModding/Sonic-Mania-Decompilation /tmp/src
cd /tmp/src

cat > /tmp/armhf.cmake <<'TC'
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR arm)
set(CMAKE_C_COMPILER arm-linux-gnueabihf-gcc)
set(CMAKE_CXX_COMPILER arm-linux-gnueabihf-g++)
set(CMAKE_LIBRARY_ARCHITECTURE arm-linux-gnueabihf)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
TC

export PKG_CONFIG_LIBDIR=/usr/lib/arm-linux-gnueabihf/pkgconfig:/usr/share/pkgconfig
unset PKG_CONFIG_PATH
cmake -B build -DCMAKE_TOOLCHAIN_FILE=/tmp/armhf.cmake -DCMAKE_BUILD_TYPE=Release -DRETRO_SUBSYSTEM=SDL2
cmake --build build -j"$(nproc)"

OUT="/work/out/armhf"
mkdir -p "$OUT/lib"
ENGINE="$(find build -type f \( -name RSDKv5U -o -name RetroEngine \) | head -n1)"
GAME="$(find build -type f \( -name 'libGame.so' -o -name 'Game.so' \) | head -n1)"
if [ -z "$ENGINE" ] || [ -z "$GAME" ]; then
  echo "No encontre ejecutable o libGame.so:"; find build -type f | head -100; exit 1
fi
cp "$ENGINE" "$OUT/RSDKv5U"
cp "$GAME" "$OUT/Game.so"
cp "$GAME" "$OUT/libGame.so"

arm-linux-gnueabihf-readelf -d "$OUT/RSDKv5U" | grep NEEDED | grep -oE 'lib[A-Za-z0-9_.+-]+\.so[.0-9]*' | grep -E 'theora|ogg|vorbis' | while read -r l; do
  cp -L "/usr/lib/arm-linux-gnueabihf/$l" "$OUT/lib/" || true
done
file "$OUT/RSDKv5U"
arm-linux-gnueabihf-readelf -d "$OUT/RSDKv5U" | grep NEEDED
