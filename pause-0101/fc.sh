cd /tmp/claude-0/s/599889995537/scratchpad/fergus; BP=../blender/v/bin/python; mkdir -p out out2
python3 fergus.py parts; $BP build.py out --far 2>&1 | grep -E "grips|rror|kB"; $BP build.py out --still 2>&1 | grep -E "rror|kB"; $BP build.py out --rope 2>&1 | grep -E "rror|kB"; FACE=sorry $BP build.py out2 --still 2>&1 | grep rror; cp out2/fergus_sorry.glb out/
python3 cross.py 3 | cut -c1-220; python3 specks.py | cut -c1-900; python3 holes.py fergus; ls -la out
