#!/bin/bash
# Puts the QA driver in the private copy of the commit and packs it. The product's own files are not touched.
Q=/tmp/claude-0/s/599889995537/scratchpad/qa-15/kitewake
cp "/home/user/game-studio/tests/kitewake/qa_driver.gd" $Q/core/driver/test_driver.gd && node $Q/tools/build.mjs test $Q/.tools/qa-build 2>&1 | tail -5
