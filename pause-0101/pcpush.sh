#!/bin/bash
# Pushes a test package for the main PC without a checkout. Usage: pcpush.sh <folder with kitewake/ and JOB.txt> <branch>
S=/tmp/claude-0/s/599889995537/scratchpad; P=$1; B=$2; R=/home/user/game-studio
export GIT_INDEX_FILE=$(mktemp -u $S/idx.XXXX); cd $R; git read-tree origin/main
T=$P; [ -d "$P/files" ] && T=$P/files; cd $T; find . -type f ! -name JOB.txt ! -name files.txt | sed "s,^./,," | while read -r f; do printf '100644 %s\t%s\n' "$(git -C $R hash-object -w --path="$f" "$T/$f")" "$f"; done | git -C $R update-index --add --index-info
printf '100644 %s\tPC-JOB.txt\n' "$(git -C $R hash-object -w $P/JOB.txt)" | git -C $R update-index --add --index-info
cd $R; c=$(printf 'Test package for the main PC, not for main\n\nCo-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>\nClaude-Session: https://claude.ai/code/session_01W2aJq1YhrK4LJV1JPe4NWw\n' | git commit-tree $(git write-tree) -p origin/main); rm -f $GIT_INDEX_FILE; unset GIT_INDEX_FILE
timeout 80 git push -q -f origin $c:refs/heads/$B 2>&1 | grep -v remote; echo "$B $c"; git diff --stat origin/main $c | tail -1
