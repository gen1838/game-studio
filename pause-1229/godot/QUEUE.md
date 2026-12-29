# Heavy jobs take turns (from 29 December)

Four cores, eleven people: 17 heavy jobs ran at once, each got a quarter of a core.
Start every heavy job (tests, flights, exports, shots, bakes, Blender) through
    /tmp/claude-0/s/599889995537/scratchpad/turn.sh <command ...>
It waits until one of three turns is free. Start it in the background with a long limit (30 minutes or more),
since waiting counts. One job per person at a time. Jobs over ten minutes in parts, so others get in.
Run only the tests your change can touch; the lead runs the full set before saving.
