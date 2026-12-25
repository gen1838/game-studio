#!/bin/bash
cd "$(dirname "$0")"; for l in $*; do timeout 110 "${BPY:-python}" build.py $l 2>&1 | grep -E "TRI|Err|built|line [0-9]"; done
