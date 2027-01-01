cd /tmp/claude-0/s/599889995537/scratchpad
sf/go.sh l7.txt --as=nobody | grep -E "ERROR|SCRIPT|SAY"; cp sf/out/n_fa.png sf/keep/z_nobody.png
sf/go.sh l7.txt --as=nobody --look=0 | grep -E "SCRIPT|SAY"; cp sf/out/n_fa.png sf/keep/z_old.png
sf/go.sh l6.txt --as=tam | grep -E "ERROR|SCRIPT|SAY"; cp sf/out/n_*.png sf/keep/
