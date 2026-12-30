# The closing view of flight 21 against main: three-way, from 64a9f44 + 21 + 20 as handed over. Prints conflicts, then writes view.patch.
L=/tmp/claude-0/s/599889995537/scratchpad/levels-b; R=/home/user/game-studio; H=$L/handover-21-view; M=${1:-main}
FILES="flights/two_kites.json flights/shared_bell.gd flights/runner.gd flights/pieces/piece.gd flights/pieces/held_view.gd tests/test_flights_bell.gd tests/test_flights_data.gd"
B=$L/vbase; T=$L/vmain; for d in $B $T; do git -C $R worktree remove --force $d 2>/dev/null; done
git -C $R worktree add --detach $B 64a9f44 >/dev/null 2>&1; git -C $R worktree add --detach $T $M >/dev/null 2>&1
( cd $B; git apply $L/handover-21/shared.patch; cp -r $L/handover-21/files/. .; git apply $L/handover-20/shared.patch $L/handover-20/others.patch; cp -r $L/handover-20/files/. . )
for f in $FILES; do n=$L/h20/kitewake/$f; o=$B/kitewake/$f; t=$T/kitewake/$f
  if [ ! -f "$o" ]; then cp $n $t; else git merge-file $t $o $n || echo "CONFLICT $f"; fi; done
( cd $T; git add -N kitewake/flights/pieces/held_view.gd; git diff > $H/view.patch; git diff --stat; grep -c only_words kitewake/ui/display.gd )
git -C $R worktree remove --force $B; git -C $R worktree remove --force $T; git -C $R apply --check $H/view.patch && echo "applies on the shared tree"
