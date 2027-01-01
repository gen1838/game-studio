#!/bin/bash
# Waits for one of three turns, oldest first, then runs the command. Usage: turn.sh <command ...>
[ -n "$TURN_HELD" ] && exec "$@"
# Started as "bash turn.sh", its name would be "bash" and it would lose its place: start again under its own name.
[ "$(cat /proc/$$/comm)" = turn.sh ] || exec /tmp/claude-0/s/599889995537/scratchpad/turn.sh "$@"
D=/tmp/claude-0/s/599889995537/scratchpad/turns; mkdir -p $D/wait
me=$(date +%s)_$$; : > "$D/wait/$me"; trap 'rm -f "$D/wait/$me"' EXIT
waiting() { # is this process still a waiting turn.sh?
  grep -qa 'turn\.sh' /proc/$1/cmdline 2>/dev/null || return 1
  local c; for c in $(pgrep -P $1); do
    case "$(cat /proc/$c/comm 2>/dev/null)" in sleep|flock|turn.sh|pgrep|cat|grep|ls|sort|rm|"") ;; *) return 1;; esac
  done; return 0
}
first() {
  local t; for t in $(ls $D/wait | sort -t_ -k1,1n -k2,2n); do
    [ "$t" = "$me" ] && return 0
    waiting ${t#*_} && return 1
    rm -f "$D/wait/$t"
  done; return 0
}
while :; do
  if first; then for i in 1 2 3; do
    exec 9>"$D/$i"
    if flock -n 9; then rm -f "$D/wait/$me"; TURN_HELD=1 nice -n 5 "$@" 9>&-; r=$?; flock -u 9; exit $r; fi
  done; fi
  sleep 2
done
