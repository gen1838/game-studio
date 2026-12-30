cd /tmp/claude-0/s/599889995537/scratchpad/ui
node disp/kitewake/tools/test.mjs --only test_ui_ 2>&1 | grep -v "^TIME" | tail -120
if [ "$1" = pics ]; then
COPY=disp node show.mjs disp_show.gd $PWD/dispshot 2560x1080
COPY=disp node show.mjs disp_film.gd $PWD/dispfilm 1920x1080
(cd disp/kitewake && git checkout project.godot && rm -f tests/show.gd)
fi
echo over
