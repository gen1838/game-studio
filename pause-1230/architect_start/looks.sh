# One film after the other, each with a turn of its own.
cd /tmp/claude-0/s/599889995537/scratchpad/film-tool
for f in $1; do ../turn.sh node kitewake/tools/film.mjs --list project/kitewake/footage/shots.json --out ../architect_start/look --look --only $f 2>&1; done
