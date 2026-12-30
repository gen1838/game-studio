#!/bin/bash
# Pushes a copy of all unfinished files (without large test pictures) to claude/unfinished-1229, only if something changed.
S=/tmp/claude-0/s/599889995537/scratchpad; cd /home/user/game-studio; B=claude/unfinished-1229
export GIT_INDEX_FILE=$S/idx.copy.$$; git read-tree HEAD
git add -A -- . ':!project/art/kitewake/painted-look' ':!tests/kitewake/evidence'; t=$(git write-tree); rm -f $GIT_INDEX_FILE; unset GIT_INDEX_FILE
old=$(cat $S/unfinished.commit); [ "$t" = "$(git rev-parse $old^{tree})" ] && { echo "nothing new since $old"; exit; }
c=$(printf 'Copy of unfinished work (not for main)\n\nCo-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>\nClaude-Session: https://claude.ai/code/session_01W2aJq1YhrK4LJV1JPe4NWw\n' | git commit-tree $t -p $old -p HEAD)
timeout 90 git push -q origin $c:refs/heads/$B 2>&1 | grep -v remote; [ "$(git ls-remote origin $B | cut -f1)" = $c ] && { echo $c > $S/unfinished.commit; git diff --stat $old $c | tail -3; echo saved $c; }
