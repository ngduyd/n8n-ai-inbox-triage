#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; OUT_DIR="$ROOT/demo"; TMP="$(mktemp -d)"; mkdir -p "$OUT_DIR"
mk(){ ffmpeg -y -f lavfi -i "color=c=#0f172a:s=1280x720:d=2" -vf "drawtext=text='$2':fontcolor=white:fontsize=52:x=(w-text_w)/2:y=(h-text_h)/2-40,drawtext=text='$3':fontcolor=#cbd5e1:fontsize=28:x=(w-text_w)/2:y=(h/2)+40" -c:v libx264 -pix_fmt yuv420p "$TMP/$1" >/dev/null 2>&1; }
mk 01.mp4 "n8n AI Inbox Triage" "classify + draft + route + log"
mk 02.mp4 "lead.json -> create_draft_and_notify" "intent=lead urgency=high"
mk 03.mp4 "support.json -> create_draft_and_task" "intent=support urgency=medium"
mk 04.mp4 "spam.json -> log_only" "no reply sent"
mk 05.mp4 "Safety: drafts only" "no auto-send, dead-letter on error"
cat > "$TMP/list.txt" <<EOF
file '$TMP/01.mp4'
file '$TMP/02.mp4'
file '$TMP/03.mp4'
file '$TMP/04.mp4'
file '$TMP/05.mp4'
EOF
ffmpeg -y -f concat -safe 0 -i "$TMP/list.txt" -c copy "$OUT_DIR/demo.mp4" >/dev/null 2>&1
echo "Wrote $OUT_DIR/demo.mp4"
