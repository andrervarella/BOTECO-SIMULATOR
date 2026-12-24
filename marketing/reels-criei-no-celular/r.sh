cd /home/claude/reel/game; n=$1; rm -f ../clip/$n.avi
timeout ${T:-120} xvfb-run -a -s "-screen 0 1708x1400x24" /home/claude/tools/godot --rendering-driver opengl3 --resolution 1708x788 --fixed-fps 30 --write-movie ../clip/$n.avi --path . -s /home/claude/reel/rec.gd -- "$@" 2>&1 | grep -E "VOZ|SCRIPT|Parse" | head -40
