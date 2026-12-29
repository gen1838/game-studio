#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; cd $S/newv/test; mkdir -p ../home; export HOME=$S/newv/home
E=$(node -p "require('/home/user/game-studio/kitewake/.tools/godot.json').editor")
[ -f ../ready ] || { timeout 110 $E --headless --path . --import > ../import.log 2>&1; touch ../ready; }
timeout 110 xvfb-run -n $((900+RANDOM%90)) -a -s "-screen 0 1600x1200x24" ./view.x86_64 --audio-driver Dummy --rendering-method gl_compatibility --resolution ${SIZE:-1200x750} -- "$@" 2>&1 | grep -iE "error|at:|expected" | grep -v vsync | head
