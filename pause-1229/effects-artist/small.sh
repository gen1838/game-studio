#!/bin/bash
# film.sh job.json : plays the last packed private game through the film check
W=/tmp/claude-0/s/599889995537/scratchpad/effects-artist; G=$W/game/kitewake/.tools
R=$(ls -t $G/run | head -1)
export XDG_DATA_HOME=$G/home XDG_CONFIG_HOME=$G/home XDG_CACHE_HOME=$G/home FILM=$1
cd $G/run/$R; nice timeout ${T:-110} xvfb-run -n 744 -a -s "-screen 0 960x540x24" ./Kitewake.x86_64 --fixed-fps 60 --audio-driver Dummy --resolution 960x540 -- --check=$CHECK 2>&1 | grep -v -i "leaked\|^Godot\|OpenGL"
