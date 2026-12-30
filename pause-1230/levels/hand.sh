#!/bin/bash
# hand-over folder: every file of mh that differs from main
set -e
cd /tmp/claude-0/s/599889995537/scratchpad/levels; P=/home/user/game-studio; O=$P/project/levels/handover-flights-9-to-15; H=$(git -C $P rev-parse --short HEAD)
rm -rf $O; mkdir -p $O
cd mh; for f in $(find kitewake -type f -not -path '*/.tools/*' -not -path '*/.godot/*' -not -name '*.uid' -not -name '*.import'); do
 if ! git -C $P show HEAD:$f 2>/dev/null | cmp -s - $f; then mkdir -p $O/$(dirname $f); cp $f $O/$f; echo "$f"; fi; done
sed "s/@MAIN@/$H/" ../NOTES3.txt > $O/NOTES.txt
