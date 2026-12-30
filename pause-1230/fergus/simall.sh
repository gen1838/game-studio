cd /tmp/claude-0/s/599889995537/scratchpad/fergus
for b in .15 .5; do for a in hang rope; do timeout 1500 python3 cloth.py $a $b; cp sim_${a}_out.npy sim_${a}_$b.npy; python3 pv.py $a x 1.9; mv _p_$a.png _p_${a}_$b.png; done; done; echo > simall.done
