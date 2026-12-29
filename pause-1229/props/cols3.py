s=open('/tmp/claude-0/s/599889995537/scratchpad/props/cols2.py').read()
s=s.replace("exec(s)","import re\ns=re.sub(r'(?m)^(\\s*)for n in L','\\\\1for n in \"great_bell great_bell_engine great_bell_runner great_hammer great_hammer_pinion great_hammer_rod great_hammer_wheel handle_bell_clapper crate crate_goose\".split()',s)\nexec(s)")
exec(s)
