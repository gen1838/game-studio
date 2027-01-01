S=/tmp/claude-0/s/599889995537/scratchpad; O=/home/user/game-studio/tests/kitewake/evidence/p5/51_owner_file_closed; mkdir -p $O; H=$S/qa-15/exehome2; rm -rf $H; mkdir -p $H/Kitewake
cp $S/qa-15/kitewake/.tools/homes/s1/Kitewake/save.json $H/Kitewake/ 2>/dev/null || find $S/qa-15/kitewake/.tools/homes/s1 -name save.json -exec cp {} $H/Kitewake/ \;
export XDG_DATA_HOME=$H XDG_CONFIG_HOME=$H XDG_CACHE_HOME=$S/qa-15/kitewake/.tools/cache DISPLAY=:178
Xvfb :178 -screen 0 1280x720x24 >/dev/null 2>&1 & XP=$!; sleep 2
python3 -c "import ctypes,time;X=ctypes.CDLL(\"libX11.so.6\");X.XOpenDisplay.restype=ctypes.c_void_p;D=ctypes.c_void_p(X.XOpenDisplay(None));X.XInternAtom(D,b\"WM_DELETE_WINDOW\",0);X.XInternAtom(D,b\"WM_PROTOCOLS\",0);X.XSync(D,0);time.sleep(400)" & HP=$!; sleep 1
pic() { import -window root $O/$1.png; }; h() { python3 $S/xhand.py "$@"; }
go() { $S/qa-15/engine/Kitewake.x86_64 --audio-driver Dummy > $O/console_$1.txt 2>&1 & G=$!; sleep 20; }
go 1; pic a1; h key Return; sleep 3; h key Return; sleep 8; pic a2; h key Escape; sleep 3; h key Escape; sleep 3; for i in 1 2 3 4 5 6 7 8; do h key Return; sleep 2; done; sleep 15; pic a3; h down Right; sleep 6; h up Right; pic a4; h close; sleep 6; kill -0 $G 2>/dev/null && { echo STILL; kill $G; }; wait $G; echo "closed in flight, code $?"
md5sum $H/Kitewake/save.json; go 2; pic b1; h key Return; sleep 4; pic b2; h close; sleep 6; kill -0 $G 2>/dev/null && { echo STILL; kill $G; }; wait $G; echo "code $?"; grep -h ERROR $O/console*; kill $HP $XP
