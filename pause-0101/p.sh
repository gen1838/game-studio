#!/bin/bash
# usage: p.sh <only> [duels]
cd /home/user/game-studio
KITEWAKE_DUELS=${2:-0} nice node kitewake/tools/test.mjs --own core,flight,pilots,rules,tests --only "$1" 2>&1 | cut -c1-400 | tail -${3:-45}
