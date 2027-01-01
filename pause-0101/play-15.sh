#!/bin/bash
# play.sh <session name> [WIDTHxHEIGHT] [home: name of a player's save folder, default fresh] ; needs the private copy, see the report
Q=/tmp/claude-0/s/599889995537/scratchpad/qa-15/kitewake
H=/home/user/game-studio/tests/kitewake; S=$1; Z=${2:-1280x720}; O=/tmp/claude-0/s/599889995537/scratchpad/qa-ev/15/$S${4:-}; mkdir -p $O
HOME_DIR=$Q/.tools/homes/${3:-fresh-$$}; mkdir -p $HOME_DIR
export XDG_DATA_HOME=$HOME_DIR XDG_CONFIG_HOME=$HOME_DIR XDG_CACHE_HOME=$Q/.tools/cache
E=$(ls -td $Q/.tools/qa-build/Kitewake.x86_64)
START=$(date +%s)
env > /dev/null; timeout -k 5 ${LIMIT:-1500} xvfb-run -a -n $((300 + $$ % 300)) -s "-screen 0 ${Z}x24" $E --fixed-fps ${FPS:-60} --audio-driver Dummy --resolution $Z -- --qa=$H/sessions/$S.gd --out=$O > $O/console.txt 2>&1
echo "exit $? in $(( $(date +%s) - START )) s"
