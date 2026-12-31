#!/bin/bash
# shots.sh sortie args... : rend les vues en 2 processus puis assemble
out=$1; shift; n=$#; h=$(( (n+1)/2 )); A="res://tools/shot.tscn --"; cd /root/w
(timeout 150 gdr --resolution 800x500 $A "${@:1:h}" & timeout 150 gdr --resolution 800x500 $A "${@:h+1}" & wait) 2>&1 | grep -E 'SCRIPT|SHADER|ERROR.*gd|tris|^ +\[0\]'
f=(); for a in "$@"; do f+=(/root/shots/${a%%;*}.png); done; python3 sheet.py /root/shots/$out.png 2 500 "${f[@]}" >/dev/null
