W=/tmp/claude-0/s/599889995537/scratchpad; R=/home/user/game-studio; cd $W
export PUT="$(cat put_h.json)" SIZE=1000x1000; ./turn.sh sf2/go.sh lh.txt --as=vesna > hv_shots.log 2>&1; mkdir -p hvp; cp sf2/out/h_*.png hvp/
rm -rf hvt; mkdir hvt; (cd $R; git archive HEAD kitewake) | tar -x -C hvt; mkdir -p hvt/kitewake/.tools; cp $R/kitewake/.tools/godot.json hvt/kitewake/.tools/; cp -r handover-vesna/kitewake hvt/; git -C $R rev-parse --short HEAD > hvt/on
python3 - <<'P'
s=open('hvt/kitewake/tests/test_look_street.gd').read();open('hvt/kitewake/tests/test_zz_vesna_street.gd','w').write(s.replace('"barnaby"','"vesna"'))
P
cd hvt; ../turn.sh node kitewake/tools/test.mjs --only test_look_street,test_zz_vesna,test_look_painted,test_pilots_vesna,test_flights_regards,test_flight_kite,test_flights_data,release > ../hv_test.log 2>&1; echo "exit $?" >> ../hv_test.log
