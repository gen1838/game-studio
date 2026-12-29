# job.sh id "command": puts it first in my queue and waits up to 590 s
cd /tmp/claude-0/s/599889995537/scratchpad; [ -n "$2" ] && echo "$2" > myjobs/$1
for i in $(seq 196); do [ -e mydone/$1.ok ] && break; sleep 3; done; [ -e mydone/$1.ok ] || echo WAITING
