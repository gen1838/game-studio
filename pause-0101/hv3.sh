cd /tmp/claude-0/s/599889995537/scratchpad; while kill -0 $(cat hv.pid) 2>/dev/null; do sleep 5; done
rm -f hvp/h_*; PUT="$(cat put_h.json)" SIZE=1000x1000 ./turn.sh sf2/go.sh lh.txt --as=vesna > hv_shots.log 2>&1; cp sf2/out/h_*.png hvp/
cp -r handover-vesna/kitewake hvt/; cd hvt; ../turn.sh node kitewake/tools/test.mjs --only test_look_street,test_zz_vesna,test_flight_kite,test_pilots_vesna.gd:test_friend,release > ../hv_test2.log 2>&1; echo "exit $?" >> ../hv_test2.log
