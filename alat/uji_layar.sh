#!/bin/sh
# Uji tampilan otomatis: alat/uji_layar.sh <detik> <pemain> <manusia>
cd "$(dirname "$0")/.." && rm -rf /tmp/layar
timeout $(($1+60)) xvfb-run -a -s "-screen 0 1080x2340x24" godot --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution 720x1560 -s tests/layar.gd -- /tmp/layar $1 $2 $3 $4 $5 2>&1 | grep -v "^$" | tail -25
