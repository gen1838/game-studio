# run.sh <out> <only> <overlay folders...>  a clean copy of HEAD with overlays, one turn
S=/tmp/claude-0/s/599889995537/scratchpad/ui; out=$1; only=$2; shift 2; R=$S/runs/$out; mkdir -p $R/kitewake; cd /home/user/game-studio
if [ ! -f $R/base ]; then git rev-parse --short HEAD > $R/base; git archive HEAD kitewake | tar x -C $R; fi
for o in "$@"; do cp -r $o/. $R/kitewake/; done
mkdir -p $R/kitewake/.tools; cp kitewake/.tools/godot.json $R/kitewake/.tools/
cd $R; /tmp/claude-0/s/599889995537/scratchpad/turn.sh timeout 1500 node kitewake/tools/test.mjs --only $only > $S/$out.txt 2>&1; echo done >> $S/$out.txt
