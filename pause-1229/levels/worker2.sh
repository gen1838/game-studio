#!/bin/bash
# Jobs one after the other from jobs.txt: "<out> <tests>"; out names that begin with w8_ run in the clone w8
while :; do
  L=$(head -1 /tmp/claude-0/s/599889995537/scratchpad/levels/jobs.txt 2>/dev/null)
  [ -z "$L" ] && break
  sed -i 1d /tmp/claude-0/s/599889995537/scratchpad/levels/jobs.txt
  case "$L" in w8_*) /tmp/claude-0/s/599889995537/scratchpad/levels/line8.sh /tmp/claude-0/s/599889995537/scratchpad/levels/$L;; *) /tmp/claude-0/s/599889995537/scratchpad/levels/line.sh /tmp/claude-0/s/599889995537/scratchpad/levels/$L;; esac
done
