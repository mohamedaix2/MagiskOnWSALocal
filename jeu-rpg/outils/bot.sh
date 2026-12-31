#!/bin/bash
# bot.sh <scenario> [ips] [resolution]
export XDG_DATA_HOME=/root/w/ud/$1; mkdir -p $XDG_DATA_HOME
timeout ${T:-100} gdr --fixed-fps ${2:-10} --resolution ${3:-1280x800} res://tools/bot.tscn -- $1 2>&1 | grep -vE 'shader_cache|leaked|cache.*file|^\s*$|ObjectDB|still in use|Vulkan 1|Godot Engine' | awk '!s[$0]++' | head -${N:-24}
