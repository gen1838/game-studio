#!/bin/bash
# hand5.sh <name> <main files to patch> -- <whole files>: builds handover-<name> against main's HEAD
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; G=/home/user/game-studio; H=$B/handover-$1; shift; rm -rf $H; mkdir -p $H/patches; cd $B/work/kitewake
P=(); while [ "$1" != "--" ]; do P+=($1); shift; done; shift
for f in "${P[@]}" "$@"; do mkdir -p $H/files/kitewake/$(dirname $f); cp $f $H/files/kitewake/$f || echo MISSING $f; done
for f in "${P[@]}"; do git -C $G show HEAD:kitewake/$f | diff -u --label a/kitewake/$f --label b/kitewake/$f - $f > $H/patches/$(basename $f).patch; (cd $G && patch -p1 --dry-run -s < $H/patches/$(basename $f).patch && echo "$f applies"); done
(cd $H; find . -type f | sort > $B/x.list; mv $B/x.list files.txt; du -sh .)
