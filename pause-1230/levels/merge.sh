#!/bin/bash
# merge.sh <base> <into: dir holding kitewake/> <out dir>: brings every kitewake file main changed since base into the copy
P=/home/user/game-studio; B=$1; I=$2; O=$3; H=HEAD
git -C $P diff --name-status --no-renames $B $H -- kitewake | while IFS=$'\t' read s f; do
  mkdir -p $O/$(dirname $f)
  if [ $s = D ]; then echo "DELETED in main $f"; continue; fi
  git -C $P show $H:$f > /tmp/claude-0/s/599889995537/scratchpad/levels/.new
  if [ $s = A ] && [ ! -e $I/$f ]; then cp .new $O/$f; continue; fi
  if [ $s = A ]; then cmp -s .new $I/$f || echo "BOTH ADDED $f"; cp .new $O/$f; continue; fi
  git -C $P show $B:$f > .base
  if cmp -s .base $I/$f; then cp .new $O/$f; else cp $I/$f .mine; git merge-file -L mine -L base -L main .mine .base .new && echo "merged $f" || echo "CONFLICT $f"; cp .mine $O/$f; fi
done
rm -f .new .base .mine
