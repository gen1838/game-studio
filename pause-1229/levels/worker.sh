#!/bin/bash
# Runs the jobs in jobs.txt one after the other: "<out> <tests>"
while :; do
  L=$(head -1 /tmp/claude-0/s/599889995537/scratchpad/levels/jobs.txt 2>/dev/null)
  [ -z "$L" ] && break
  sed -i 1d /tmp/claude-0/s/599889995537/scratchpad/levels/jobs.txt
  /tmp/claude-0/s/599889995537/scratchpad/levels/line.sh /tmp/claude-0/s/599889995537/scratchpad/levels/$L
done
