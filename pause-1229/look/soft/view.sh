cd /tmp/claude-0/s/599889995537/scratchpad/look/soft; (setsid ./go.sh "$@" >/dev/null 2>&1 &); sleep 5; until [ -e done ]; do sleep 2; done; grep -v vsync log_$1
