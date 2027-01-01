W=/tmp/claude-0/s/599889995537/scratchpad; cd $W; rm -f six.done; ./turn.sh bash vmake.sh >vrun.log 2>&1
cat > sixb.sh <<'F'
cd /tmp/claude-0/s/599889995537/scratchpad
sf/go.sh l7.txt --as=nobody | grep -E "ERROR|SCRIPT|SAY"; cp sf/out/n_fa.png sf/keep/z_nobody.png
sf/go.sh l7.txt --as=nobody --look=0 | grep -E "SCRIPT|SAY"; cp sf/out/n_fa.png sf/keep/z_old.png
sf/go.sh l6.txt --as=tam | grep -E "ERROR|SCRIPT|SAY"; cp sf/out/n_*.png sf/keep/
F
SIZE=1400x1400 ./turn.sh bash sixb.sh >six.log 2>&1; echo done >six.done
