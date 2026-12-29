S=/tmp/claude-0/s/599889995537/scratchpad; O=$S/qa-ev/nl/70_owner_file; mkdir -p $O; H=$S/qa-nl/exehome; rm -rf $H; mkdir -p $H
export XDG_DATA_HOME=$H XDG_CONFIG_HOME=$H XDG_CACHE_HOME=$S/qa-nl/kitewake/.tools/cache DISPLAY=:181
Xvfb :181 -screen 0 1280x720x24 >/dev/null 2>&1 & XP=$!; sleep 2
python3 -c 'import ctypes,time;X=ctypes.CDLL("libX11.so.6");X.XOpenDisplay.restype=ctypes.c_void_p;D=ctypes.c_void_p(X.XOpenDisplay(None));X.XInternAtom(D,b"WM_DELETE_WINDOW",0);X.XInternAtom(D,b"WM_PROTOCOLS",0);X.XSync(D,0);time.sleep(400)' & HP=$!; sleep 1
pic() { import -window root $O/$1.png; }; h() { python3 $S/xhand.py "$@"; }
$S/qa-nl/engine/Kitewake.x86_64 --audio-driver Dummy > $O/console_1.txt 2>&1 & G=$!; sleep 25; pic a1; h move 640 400; h key Return; sleep 45; pic a2; h key F2; sleep 6; pic a3; h key F2; sleep 5; for y in 420 440 460 480 500; do h move 640 $y; sleep .4; done; sleep 8; pic a4; h key Escape; sleep 4; h key F2; sleep 4; pic a5; h key F2; sleep 3; h close; sleep 6
kill -0 $G 2>/dev/null && { echo STILL; kill $G; }; wait $G; echo "closed in flight, code $?"; grep -h ERROR $O/console*; kill $HP $XP
