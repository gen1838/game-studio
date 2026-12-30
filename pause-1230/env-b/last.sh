#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; ./ladle_bake.sh; grep -q "NOTE ladle: .* 0 wrong" ladle_run.log && ! grep -q "without a foot" ladle_run.log && ./hand3.sh > hand3.log 2>&1
