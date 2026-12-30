export HOME=/tmp/claude-0/s/599889995537/scratchpad/ui/chk; cd /tmp/claude-0/s/599889995537/scratchpad/ui
timeout 90 /nix/store/4cwc9kf3vx55avsj3q7c35nkd90r795c-godot-4.8-stable/libexec/godot.linuxbsd.editor.x86_64 --headless --path chk2 --import 2>&1 | grep -i error
timeout 60 xvfb-run -a -s "-screen 0 1280x720x24" /nix/store/4cwc9kf3vx55avsj3q7c35nkd90r795c-godot-4.8-stable/libexec/godot.linuxbsd.editor.x86_64 --path chk2 --audio-driver Dummy --resolution 1280x720 2>&1 | tail -25
