W=/tmp/claude-0/s/599889995537/scratchpad/flight/load; export XDG_DATA_HOME=$W/home XDG_CONFIG_HOME=$W/home XDG_CACHE_HOME=$W/home
timeout ${2:-110} $(cat /tmp/claude-0/s/599889995537/scratchpad/godot/engine.txt)/bin/godot --headless --path $W/main/kitewake res://$1.tscn 2>&1 | grep -v "^$" | cut -c1-230
