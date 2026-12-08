#!/bin/sh
/etc/init.d/S31emulationstation stop
sh "$(dirname "$0")/../SonicMania.sh"
/etc/init.d/S31emulationstation start
