#!/bin/bash
# Removes packed test programs (.tools/run/<build id>) that nobody uses and that are older than 40 minutes. test.mjs builds them again.
S=/tmp/claude-0/s/599889995537/scratchpad; cd $S; use=$(ps -eo args); n=0
while read -r d; do b=$(basename "$d"); [[ $b =~ ^[0-9a-f]{12}$ ]] || continue; grep -q "$b" <<<"$use" && continue; rm -rf "$d"; n=$((n+1)); done < <(timeout 40 find . -maxdepth 10 -type d -path '*/run/*' -prune -mmin +180 2>/dev/null)
echo "removed $n"; df -h / | tail -1
