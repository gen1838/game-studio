for i in $(seq ${2:-110}); do grep -q EXIT $1 2>/dev/null && break; sleep 5; done; grep -v PICTURE $1 2>/dev/null | cut -c1-420 | tail -${3:-40}
