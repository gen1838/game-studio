# The owner's own file (its game data) with the Linux engine of the same version, real X input, no driver.
S=/tmp/claude-0/s/599889995537/scratchpad; EXE=$S/ownerset/kitewake/builds/kite-6b823e88cc20-windows/Kitewake.exe
O=/home/user/game-studio/tests/kitewake/evidence/p4/50_owner_file; mkdir -p $O; rm -rf $S/qa-own/exehome; mkdir -p $S/qa-own/exehome $S/qa-own/engine

EXE=;export XDG_DATA_HOME=$S/qa-own/exehome XDG_CONFIG_HOME=$S/qa-own/exehome XDG_CACHE_HOME=$S/qa-own/kitewake/.tools/cache DISPLAY=:177
Xvfb :177 -screen 0 1280x720x24 >/dev/null 2>&1 & XP=$!; sleep 2
h() { python3 $S/xhand.py "$@"; }; pic() { import -window root $O/$1.png; echo "$(date +%T) $1"; }
go() { $S/qa-own/engine/engine.x86_64 --main-pack $EXE --audio-driver Dummy > $O/console_$1.txt 2>&1 & G=$!; sleep 25; }
go 1; pic a1_title; h key Return; sleep 3; pic a2_after_enter; sleep 45; pic a3; h down Down; sleep 12; h up Down; pic a4_dive; sleep 20; pic a5; h key Escape; sleep 5; pic a6_pause
h key Down; sleep 1; h key Down; sleep 1; h key Down; sleep 1; h key Down; sleep 2; pic a7_pause_down; h key Return; sleep 6; pic a8_harbour
for i in 1 2 3 4 5; do h key Down; sleep 1; done; pic a9; h key Return; sleep 5; pic b1_title; for i in 1 2 3 4 5; do h key Down; sleep 1; done; pic b2; h key Return; sleep 8; pic b3_after_leave
kill -0 $G 2>/dev/null && { echo "still running"; kill $G; } || { wait $G; echo "left by itself, code $?"; }
find $S/qa-own/exehome -type f | sed "s#$S/##"; go 2; pic c1_second_start; kill $G; kill $XP; echo EXE DONE
