#!/bin/bash
# pcjob.sh <name> <folder with kitewake/ or files/kitewake/> <job.json> [minutes to wait, default 110]
# Pushes one job for the main PC, waits WITHOUT any agent thinking, and unpacks the results into <folder>/pc-done/<name>.
# job.json: {"steps":[{"tool":"test|bake|shot|measure|build","args":["--only","test_sky"],"env":{"KITEWAKE_LONG":"1"}}],"collect":["kitewake/sky/baked/shrug.res"]}
set -u; S=/tmp/claude-0/s/599889995537/scratchpad; N=$1; P=$(realpath "$2"); J=$(realpath "$3"); M=${4:-110}; R=/home/user/game-studio
[[ $N =~ ^[a-z0-9-]{3,40}$ ]] || { echo "name: small letters, digits, -"; exit 2; }
node -e 'const j=JSON.parse(require("fs").readFileSync(process.argv[1]));for(const s of j.steps)if(!["test","bake","shot","measure","build"].includes(s.tool))throw Error("tool "+s.tool)' "$J" || exit 2
export GIT_INDEX_FILE=$(mktemp -u $S/idx.XXXX); cd $R; git fetch -q origin main; git read-tree origin/main
T=$P; [ -d "$P/files" ] && T=$P/files; cd "$T"
find kitewake -type f ! -path '*/.tools/*' ! -path '*/builds/*' ! -path '*/.godot/*' | while read -r f; do printf '100644 %s\t%s\n' "$(git -C $R hash-object -w --path="$f" "$T/$f")" "$f"; done | git -C $R update-index --add --index-info
printf '100644 %s\tPC-JOB.json\n' "$(git -C $R hash-object -w "$J")" | git -C $R update-index --add --index-info
cd $R; c=$(printf 'Job for the main PC, not for main: %s\n\nCo-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>\nClaude-Session: https://claude.ai/code/session_01W2aJq1YhrK4LJV1JPe4NWw\n' "$N" | git commit-tree $(git write-tree) -p origin/main); rm -f $GIT_INDEX_FILE; unset GIT_INDEX_FILE
git push -q -f origin $c:refs/heads/claude/pc-job-$N 2>&1 | grep -v remote; echo "sent $N $c"
end=$(( $(date +%s) + M*60 ))
while [ $(date +%s) -lt $end ]; do
  if git ls-remote --exit-code origin refs/heads/claude/pc-done-$N >/dev/null 2>&1; then
    git fetch -q origin +refs/heads/claude/pc-done-$N:refs/remotes/origin/claude/pc-done-$N
    if [ "$(git show origin/claude/pc-done-$N:JOB-COMMIT 2>/dev/null | tr -d '\r\n')" = $c ]; then
      mkdir -p $P/pc-done/$N; git archive origin/claude/pc-done-$N | tar x -C $P/pc-done/$N; echo "done, results in $P/pc-done/$N"; tail -5 $P/pc-done/$N/all.txt; exit 0; fi
  fi; sleep 45
done; echo "NO ANSWER from the main PC in $M minutes: off, asleep or in use. Run it here through turn.sh."; exit 3
