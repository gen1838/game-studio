# flown.sh <main|base> <checks>: prints FLOWN lines of the newest build
W=/tmp/claude-0/s/599889995537/scratchpad/flight/load; D=$W/$1/kitewake/.tools/run; cd $D/$(ls -t $D | head -1)
export XDG_DATA_HOME=$W/home-$1-$$ XDG_CONFIG_HOME=$W/home-$1-$$ XDG_CACHE_HOME=$W/home-$1-$$
timeout 900 ./Kitewake.x86_64 --fixed-fps 15 --audio-driver Dummy --headless -- --check=$2 2>&1 | grep -E "FLOWN|FAIL|TIME|NOTE|^     |ERROR" | cut -c1-420
rm -rf $W/home-$1-$$
