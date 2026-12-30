cd /tmp/claude-0/s/599889995537/scratchpad/ui
node full/kitewake/tools/test.mjs --only test_ui_lamps,test_ui_flight 2>&1 | grep -v "^TIME" | tail -25
node show.mjs lamps_show.gd /tmp/claude-0/s/599889995537/scratchpad/ui/lampshot 1920x1080
cd full/kitewake && git checkout project.godot && rm -f tests/show.gd
echo over
