# pfilm.sh name args... : one piece, 1920x1080, 30 pictures a second, loading cut away -> /tmp/promo/name.mp4
cd /home/claude/stairbound/apps/godot-client; mkdir -p /tmp/promo; n=$1; shift; s=$(date +%s)
timeout ${TO:-560} xvfb-run -a -s "-screen 0 1920x1080x24" /tmp/godot/godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 1920x1080 --fixed-fps 30 --write-movie /tmp/promo/$n.avi -- --th --nosong --out=/tmp/promo "$@" > /tmp/promo/$n.log 2>&1
grep -aE "^FILM|ACT|SHOW|SCRIPT|gd:|differ|PARRY" /tmp/promo/$n.log | head -20; ffprobe -v 0 -show_entries format=duration -of csv=p=0 /tmp/promo/$n.avi; echo "$(($(date +%s)-s)) s"
