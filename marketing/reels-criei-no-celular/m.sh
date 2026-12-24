cd /home/claude/reel/game; rm -f ../clip/$1.avi
timeout ${T:-110} xvfb-run -a -s "-screen 0 1708x1400x24" /home/claude/tools/godot --rendering-driver opengl3 --resolution ${R:-1080x1350} --fixed-fps 30 --write-movie ../clip/$1.avi ${Q:+--quit-after $Q} --path . -- --demo --cena=$1 2>&1 | grep -E "FALA|NPC|SCRIPT|Parse" | head
