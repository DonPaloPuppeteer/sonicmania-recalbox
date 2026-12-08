# Sonic Mania (decomp RSDKv5) para Recalbox - pestana Ports

El paquete NO incluye Data.rsdk. Cada quien pone el suyo, de su copia legal.

## 1. Compilar (gratis, en GitHub, sin instalar nada)
1. Crea cuenta en https://github.com y un repositorio PUBLICO nuevo (necesario para el runner ARM gratis).
2. Sube TODO el contenido de este zip al repo (incluida la carpeta .github, scripts y files).
3. Pestana Actions > "Build Sonic Mania Recalbox" > Run workflow.
4. Espera (el armhf es lento por emulacion; puede tardar 30-60 min).
5. Al terminar, abajo en Artifacts descarga "SonicMania-Recalbox" y descomprimelo.

## 2. Instalar en Recalbox
1. Copia SonicMania.sh y la carpeta SonicMania/ a /recalbox/share/roms/ports/ (por red: \\recalbox\share\roms\ports).
2. Pon tu Data.rsdk dentro de SonicMania/.
3. En Recalbox: Ajustes > actualizar lista de juegos. Aparece en Ports.

## Si algo falla
- Mira SonicMania/log.txt en la Pi, o ejecuta SonicMania.sh por SSH.
- Si el workflow falla, copiame el error del paso que salga en rojo.
- Pi 3 lenta: baja pixWidth en settings.ini.
- Si quieres modificar el juego, haz fork de Sonic-Mania-Decompilation y cambia la URL en scripts/build_in_container.sh.
