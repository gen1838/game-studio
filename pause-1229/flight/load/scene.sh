#!/bin/bash
# scene.sh <scene> <log> <seconds> [window]: runs a scene in the imported stage. Everything goes into the log at once;
# a script error or the limit ends it, so that it never holds a turn for nothing.
W=/tmp/claude-0/s/599889995537/scratchpad/flight/load; S=$W/main/kitewake/.tools/stage/test
export XDG_DATA_HOME=$W/home XDG_CONFIG_HOME=$W/home XDG_CACHE_HOME=$W/home
G=$(cat /tmp/claude-0/s/599889995537/scratchpad/godot/engine.txt)/bin/godot; : > $2
if [ "$4" = window ]; then
  setsid xvfb-run -a -s "-screen 0 1280x720x24" timeout $3 $W/../../godot/godot-run --path $S --fixed-fps 60 --resolution 960x540 --audio-driver Dummy res://$1.tscn > $2 2>&1 &
else setsid timeout $3 $G --headless --path $S --fixed-fps 60 --audio-driver Dummy res://$1.tscn > $2 2>&1 & fi
p=$!
while kill -0 $p 2>/dev/null; do grep -q "SCRIPT ERROR" $2 && { sleep 1; kill -- -$p; echo "ENDED: script error" >> $2; break; }; sleep 1; done
echo EXIT >> $2
