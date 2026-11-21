#!/usr/bin/env bash
# render-layout-v0.3.sh: committed renders of the measured room + layout v0.3 (DCL-T26).
# True F6 / Manifold renders, $fn=64, --hardwarnings (Makefile RENDER_FLAGS convention).
# Camera coordinates are in mm, model frame (see models/layout-v0.3.scad header).
set -euo pipefail
cd "$(dirname "$0")/.."
export OPENSCADPATH="$PWD/models/lib"
SCAD=models/layout-v0.3.scad
OUT=renders/layout-v0.3
mkdir -p "$OUT"
R=(--render --backend Manifold --hardwarnings -D '$fn=64' --imgsize=1600,1000)

# (1) Main camera view: a6400 + Sigma 16mm (~73° horizontal), eye above the monitor,
#     looking level at the Alex wall. Squeeze K=2.308 emulates the wide lens.
CAM=(-D 'CAM_K=2.308' -D 'CAM_EYE=[31.5,108,49.5]' -D 'CAM_YAW=-90' --projection=p
     --camera=800.1,2743.2,1257.3,800.1,0,1257.3)
for m in wood black white; do
  openscad "${R[@]}" "${CAM[@]}" -D "TOP_MAT=\"$m\"" -o "$OUT/01-camera-view-$m.png" "$SCAD"
done

# (2) Overview: from high above the desk-wall / window-wall corner, those two walls cut away,
#     looking across the room at the plum Alex wall and the L.
openscad "${R[@]}" -D 'HIDE_DESK_WALL=true' -D 'HIDE_WINDOW_WALL=true' --projection=p \
  --camera=-2540,5588,5334,1651,1016,254 -o "$OUT/02-overview.png" "$SCAD"

# (3) The L from the doorway: standing eye height (~62"), looking down toward the bench/counter
#     corner. Squeeze K=2.0 for a phone-camera-like wide view (tilted gaze: approximate).
openscad "${R[@]}" -D 'CAM_K=2.0' -D 'CAM_EYE=[103,64,62]' -D 'CAM_YAW=-150' --projection=p \
  --camera=2616.2,1625.6,1574.8,1736.4,1117.6,1232 -o "$OUT/03-l-from-doorway.png" "$SCAD"

# (4) Top-down plan (orthographic).
openscad "${R[@]}" --projection=o --camera=0,0,0,0,0,0,9000 --viewall --autocenter \
  -o "$OUT/04-top-down.png" "$SCAD"
ls -l "$OUT"
