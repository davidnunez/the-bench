#!/usr/bin/env bash
# sweep-video.sh: turn the declutter walkthrough video into a transcript + stills
# for Claude to build inventory/office-keep.yaml from (Phase 6.1, D-18).
# Usage: scripts/sweep-video.sh <video> [out_dir] [seconds_per_frame]
# Needs: ffmpeg (brew) and mlx-whisper in ~/.local/share/venvs/mlx-whisper.
# Raw video and frames stay OUT of git (large, private); only chosen stills get
# copied into pulses/002-declutter/.
set -euo pipefail
VIDEO="${1:?usage: $0 <video> [out_dir] [seconds_per_frame]}"
OUT="${2:-$HOME/Movies/bench-declutter/$(date +%F)-sweep}"
EVERY="${3:-5}"
WHISPER="$HOME/.local/share/venvs/mlx-whisper/bin/mlx_whisper"
mkdir -p "$OUT/frames"
echo "→ frames every ${EVERY}s → $OUT/frames"
ffmpeg -loglevel error -y -i "$VIDEO" -vf "fps=1/${EVERY},scale=1280:-2" -q:v 3 "$OUT/frames/t%04d.jpg"
# frame tNNNN.jpg ≈ (NNNN-1)*EVERY seconds into the video
echo "→ transcript (local, mlx-whisper large-v3-turbo) → $OUT"
"$WHISPER" "$VIDEO" --model mlx-community/whisper-large-v3-turbo \
  --output-format all --output-dir "$OUT" >/dev/null
echo "done: $(ls "$OUT/frames" | wc -l | tr -d ' ') frames, transcript $(ls "$OUT"/*.srt)"
