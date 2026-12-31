#!/bin/bash
# sim.sh <scenario> [graine] : partie simulée sans affichage
export XDG_DATA_HOME=/root/w/ud/$1$2 ; mkdir -p $XDG_DATA_HOME
timeout ${T:-110} /root/w/dl/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 30 --path /root/w/game --audio-driver Dummy res://tools/bot.tscn -- $1 $2 2>&1 | grep -vE 'shader_cache|leaked|^\s*$|ObjectDB|still in use|Godot Engine' | awk '!s[$0]++' > /root/w/sim_$1$2.txt
