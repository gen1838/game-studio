cd /tmp/claude-0/s/599889995537/scratchpad/look/soft; T=/tmp/claude-0/s/599889995537/scratchpad/turn.sh; rm -f b?.done b?.log j5.done rock.done; export SIZE=640x360
$T node countset.mjs test_look_painted.gd,test_look_street.gd > b1.log 2>&1; touch b1.done
$T node countset.mjs test_sky_world.gd > b2.log 2>&1; touch b2.done
$T node countset.mjs test_core_preparing.gd,test_core_cover.gd > b3.log 2>&1; touch b3.done
export SIZE=1600x900
$T ./go.sh rock --v=2; touch rock.done
$T ./go.sh n4 --far=1 --who=barnaby,raider; $T ./go.sh n5 --far=1 --bank=1.0; touch j5.done
