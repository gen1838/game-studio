#!/bin/bash
# land.sh "subject": commit everything in the clean copy, push to main, bring the working tree along without touching unfinished files
set -e
R=/home/user/game-studio; W=/tmp/claude-0/s/599889995537/scratchpad/ownerset
cd $W; git add -A kitewake; L=$(git diff --cached --name-only)
git commit -qm "$1

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01W2aJq1YhrK4LJV1JPe4NWw"
git fetch -q origin main; git rebase -q origin/main; git push -q origin HEAD:main; NEW=$(git rev-parse HEAD); cd $R; OLD=$(git rev-parse HEAD); git reset -q --soft $NEW
for f in $L; do
  if ! git cat-file -e $NEW:$f 2>/dev/null; then # deleted by this commit
    if [ ! -e $f ]; then echo "gone already $f"; elif git show $OLD:$f 2>/dev/null | cmp -s - $f; then rm $f; echo "deleted $f"; else echo "TREE DIFFERS (deleted in main) $f"; fi; continue
  fi
  mkdir -p "$(dirname $f)"
  if [ ! -e $f ] && ! git cat-file -e $OLD:$f 2>/dev/null; then git show $NEW:$f > $f; echo "new $f"
  elif git show $OLD:$f 2>/dev/null | cmp -s - $f; then git show $NEW:$f > $f; echo "updated $f"
  elif git show $NEW:$f | cmp -s - $f; then echo "already $f"; else echo "TREE DIFFERS $f"; fi
done; git reset -q; git log -1 --format='%h %s'; git status -sb | head -1
