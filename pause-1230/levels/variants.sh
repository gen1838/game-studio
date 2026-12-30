#!/bin/bash
# variants.sh <out> <layout>... : builds each and flies them all in one run
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S; out=$1; shift
for v in "$@"; do python3 crack/make.py crack/$v.json crack/$v | grep "WAY\|triangles"; done
CRACK=$(IFS=,; echo "$*") ./crack.sh $S/$out test_flights_crack.gd:test_fly
grep "FLOWN\|SCRIPT\|finished" $S/$out | sed -E 's/seen 0.0.*(last bend [0-9.]+).*(exit [0-9.]+ s [0-9]+).*; (out [0-9.]+)/\1 \2 \3/' | cut -c1-430
