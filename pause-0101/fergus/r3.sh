cd /tmp/claude-0/s/599889995537/scratchpad/fergus; B=/tmp/claude-0/s/599889995537/scratchpad/blender/v/bin/python
mkdir -p out; python3 cross.py 3 | cut -c1-200; python3 fergus.py close | cut -c1-60; python3 fergus.py parts; python3 sheet.py
$B build.py out --far 2>&1 | grep -E "kB|rror|Trace|grips|pilot|head"|cut -c1-300; $B build.py out --still 2>&1 | grep -E "kB|rror|Trace|pilot"|cut -c1-300; ls -la out
