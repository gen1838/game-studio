#!/bin/bash
cd "$(dirname "$0")"
./go.sh doorstep
for s in flight mind_the_goat bell_in_cloud h06 h08 h13 h17 h20 snow rain; do NOPACK=1 ./go.sh $s; done
NOPACK=1 ./go.sh seven black; cp out/seven.png out/seven-black.png; NOPACK=1 ./go.sh seven
