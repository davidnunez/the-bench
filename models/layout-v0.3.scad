// ─────────────────────────────────────────────────────────────────────────────
// layout-v0.3.scad — the measured office + layout v0.3 (DCL-T11…T24, 2026-11-21)
// ─────────────────────────────────────────────────────────────────────────────
//
// Self-contained render scene. Geometry is authored in INCHES (as measured by
// David on 2026-11-21, docs/layout/2026-11-21/measurements.md) and scaled to mm
// at the top level, so the numbers here read 1:1 against the measurement log.
//
// Plan frame (matches docs/layout/2026-11-21/layout-v0.3.svg):
//   plan x: window wall x=0  →  door wall x=106.5
//   plan y: desk wall y=0    →  Alex wall y=120
// Model frame: X = plan x, Y = 120 - plan y (so a top-down view reads like the
// SVG plan), Z up from the finished floor.
//
// NOTE: params.scad / shell.scad still use the OLD estimated orientation
// (closet SW, door "west"). This file does not use their room geometry; it
// includes params.scad only for the COLOR_* brand tokens (ADR-001, ADR-004).
// Reconciling params.scad itself is plan 04-03.
// ─────────────────────────────────────────────────────────────────────────────

include <../params.scad>

// ── Render toggles (override with -D on the CLI) ─────────────────────────────
TOP_MAT   = "wood";   // L-top material: "wood" | "black" | "white"
HIDE_DESK_WALL = false;  // cut away for overview renders
HIDE_DOOR_WALL = false;
HIDE_ALEX_WALL = false;
HIDE_WINDOW_WALL = false;
SHOW_PERSON = true;

// ── Units ────────────────────────────────────────────────────────────────────
IN = 25.4;

// ── Measured room (inches) — 2026-11-21 ──────────────────────────────────────
RW = 106.5;   // desk wall / Alex wall length (window wall → door wall)
RD = 120;     // window wall / door wall length (desk wall → Alex wall)
RH = 108.5;   // ceiling height
WT = 4;       // wall thickness for the render (not measured)
BASE_H = 8;   // baseboard height (measured ~8")
BASE_T = 0.75;

// ── Style colours (new; not brand type-inks unless noted) ────────────────────
WALL_LIGHT   = "#ece6da";   // existing light walls, left unpainted (T19)
PLUM_WALL    = "#3a1f45";   // deep plum paint, Alex wall only (T19); exact shade TBD vs a filament swatch
OPENGRID_BLK = COLOR_INK;   // black-printed ABS openGrid (T19) — base ink, no type meaning
ALEX_WHITE   = "#f4f4f2";   // IKEA Alex units
FLOOR_WOOD   = "#6e4a32";   // existing hardwood
BASEBOARD    = "#f7f5f0";
TRIM_WHITE   = "#f7f5f0";
DESK_TOP     = "#2b2a30";   // current sit/stand desk top (approx.)
WOOD_TOP     = "#b98552";   // L-top variant: warm wood
BLACK_TOP    = "#1f1d24";   // L-top variant: black
WHITE_TOP    = "#f2efe8";   // L-top variant: white
CURTAIN_DARK = "#2a2230";   // dark curtain over tall storage (T17)
RUG          = "#8c7d6e";   // rug colour is an open style call (T22); neutral placeholder
LED_WARM     = "#ffd9a0";   // warm wall-wash strip (T20)
GLASS        = "#bcd7e6";
PERSON       = "#9a8f88";   // neutral placeholder figure
METAL        = "#3c3c40";
SOFTBOX      = "#f8f6f0";

function top_color() = TOP_MAT == "black" ? BLACK_TOP : TOP_MAT == "white" ? WHITE_TOP : WOOD_TOP;

// plan → model helpers
function my(p) = RD - p;                      // plan y → model Y
module at(px, py, z=0) translate([px, my(py), z]) children();
// box from plan rectangle [x0,x1]×[y0,y1], z0..z1
module pbox(x0, x1, y0, y1, z0, z1) translate([x0, my(y1), z0]) cube([x1-x0, y1-y0, z1-z0]);

// ── Room shell ───────────────────────────────────────────────────────────────
module floor_slab() color(FLOOR_WOOD) translate([-WT, -WT, -1]) cube([RW+2*WT, RD+2*WT, 1]);

module window_wall() {   // x = 0, window plan y 8..46.5, sill 24.5, top 90.5
  color(WALL_LIGHT) difference() {
    pbox(-WT, 0, -WT, RD+WT, 0, RH);
    pbox(-WT-1, 1, 9.5, 45, 26, 89);   // glass opening inside the trim
  }
  color(TRIM_WHITE) difference() {    // trim frame
    pbox(0, 0.75, 8, 46.5, 24.5, 90.5);
    pbox(-1, 2, 9.5, 45, 26, 89);
  }
  color(GLASS) pbox(-2, -1.5, 9.5, 45, 26, 89);
  color(CURTAIN_DARK) { pbox(0.8, 2, 4, 12, 22, 96); pbox(0.8, 2, 42.5, 50.5, 22, 96); } // blackout curtain, open
}
module desk_wall()  color(WALL_LIGHT) pbox(-WT, RW+WT, -WT, 0, 0, RH);
module alex_wall()  color(PLUM_WALL)  pbox(-WT, RW+WT, RD, RD+WT, 0, RH);
module door_wall() {     // x = 106.5, opening plan y 35.5..77.5 (incl. trim), 84.5 tall
  color(WALL_LIGHT) difference() {
    pbox(RW, RW+WT, -WT, RD+WT, 0, RH);
    pbox(RW-1, RW+WT+1, 37, 76, -1, 83);
  }
  color(TRIM_WHITE) difference() { pbox(RW-0.75, RW, 35.5, 77.5, 0, 84.5); pbox(RW-1, RW+1, 37, 76, -1, 83); }
  color(TRIM_WHITE) pbox(RW+0.5, RW+2.2, 37, 76, 0, 83);   // door leaf (closed)
}
module baseboards() color(BASEBOARD) {
  pbox(0, RW, 0, BASE_T, 0, BASE_H);                 // desk wall
  pbox(0, RW, RD-BASE_T, RD, 0, BASE_H);             // Alex wall
  pbox(0, BASE_T, 0, RD, 0, BASE_H);                 // window wall
  pbox(RW-BASE_T, RW, 30.5, 35.5, 0, BASE_H);        // door wall, closet→door
  pbox(RW-BASE_T, RW, 77.5, RD, 0, BASE_H);          // door wall, door→Alex
}

// ── Closet (juts 30.5" from the desk wall, x 69.5..106.5) ────────────────────
module closet() {
  color(WALL_LIGHT) pbox(69.5, RW, 0, 30.5, 0, RH);
  color(TRIM_WHITE) pbox(74, RW, 30.5, 31.3, 0, 85);           // closet door incl. trim
  color("#d9d4c8") pbox(76, 104.5, 31.3, 31.6, 0, 83);         // door panel line
}

// door swing arcs on the floor (keep-clear zones)
module arc(cx, cy, r, a0, a1) at(cx, cy, 0.05) color("#9a9a9a")
  rotate([0, 0, a0]) rotate_extrude(angle=a1-a0) translate([r-0.4, 0]) square([0.8, 0.2]);
module swings() {
  arc(105, 30.5, 29, 180, 270);    // closet door: hinge at the door-wall end, swings into the room
  arc(RW, 75, 37, 90, 180);        // room door: hinge at the Alex end, swings into the room
}

// ── Main desk (T11, T24): 60×30 sit/stand, slid to leave an 8" gap to the closet
DX0 = 1.5; DX1 = 61.5; DESK_Z = 29;
module main_desk() {
  color(DESK_TOP) pbox(DX0, DX1, 0.5, 30.5, DESK_Z-1, DESK_Z);
  color(METAL) { pbox(DX0+3, DX0+5, 12, 18, 0, DESK_Z-1); pbox(DX1-5, DX1-3, 12, 18, 0, DESK_Z-1);
                 pbox(DX0+1, DX0+7, 2, 28, 0, 1); pbox(DX1-7, DX1-1, 2, 28, 0, 1); }
  // curved ultrawide (Acer XR342CKP, ~32" wide, 1800R)
  R = 70.9; ang = 32/R*180/PI;
  color(COLOR_INK) at(31.5, 6 + R, 33) rotate([0,0,90-ang/2]) rotate_extrude(angle=ang) translate([R, 0]) square([0.8, 14]);
  color(METAL) pbox(30.5, 32.5, 1, 5, DESK_Z, 34);
  // main camera centred above the monitor (T12), lens toward the Alex wall
  color(COLOR_INK) { pbox(29, 34, 6, 8.5, 48, 51); at(31.5, 8.5, 49.5) rotate([90,0,0]) cylinder(d=2.6, h=3.2, $fn=32); }
  color(METAL) pbox(31, 32, 3, 6, 47, 49);
  // paper station (T18, T24): scanner shelf on the closet side face, shredder + trash under the right end
  color(WHITE_TOP) pbox(61.5, 69.5, 4, 26, 38, 39);
  color("#e9e9e9") pbox(62.5, 69.3, 6, 18, 39, 45);
  color("#555") pbox(48, 58, 18, 29, 0, 22);
  color("#3a3a3a") pbox(50, 58, 2, 12, 0, 14);
  color("#efefef") pbox(4, 19, 6, 27, 0, 27);      // 2-drawer file cabinet (if it clears)
}

// chair + seated placeholder figure (≈34" from the camera)
module person() {
  color(METAL) { at(31.5, 47, 0) cylinder(d=24, h=1.5, $fn=5); at(31.5, 47, 0) cylinder(d=2, h=18); }
  color("#2b2b2b") { pbox(23.5, 39.5, 39, 55, 18, 20.5); pbox(23.5, 39.5, 52, 54.5, 20.5, 42); }
  if (SHOW_PERSON) color(PERSON) {
    at(31.5, 45, 20.5) scale([1, 0.7, 1]) cylinder(d=15, h=19, $fn=40);
    at(31.5, 44, 47) sphere(d=9, $fn=40);
    at(31.5, 44.5, 39.5) cylinder(d=4, h=4, $fn=20);
  }
}

// ── The bar over the desk (T13): plan y 22, ~96" up, window wall → closet side
module bar_rig() {
  color(METAL) at(0, 22, 96) rotate([0, 90, 0]) cylinder(d=1.5, h=69.5, $fn=24);
  // key light (Godox SL60W + 27" deep parabolic) on a drop near the window end (T14)
  color(METAL) at(10, 22, 70) cylinder(d=1, h=26, $fn=16);
  kx=10; ky=22; kz=68; tx=31.5; ty=44; tz=47;
  dx = tx-kx; dy = -(ty-ky); dz = tz-kz;            // model-frame direction to the subject
  yaw = atan2(dy, dx); pitch = atan2(dz, sqrt(dx*dx+dy*dy));
  at(kx, ky, kz) rotate([0, 0, yaw]) rotate([0, 90 - pitch, 0]) {
    color(SOFTBOX) translate([0,0,2]) cylinder(d1=9, d2=27, h=15, $fn=48);
    color("#ffffff") translate([0,0,17]) cylinder(d=26.5, h=0.3, $fn=48);
    color(COLOR_INK) translate([0,0,-6]) cylinder(d=6, h=8, $fn=24);
  }
  // mic on an overhead drop (T13), just above the frame
  color(METAL) { at(31.5, 22, 68) cylinder(d=0.8, h=28, $fn=16); pbox(31.1, 31.9, 22, 37, 67.5, 68.5); }
  color(COLOR_INK) at(31.5, 38, 61) rotate([25, 0, 0]) cylinder(d=1.2, h=7, $fn=16);   // just above the 16mm frame
}

// ── The 30" L (T15, T16): maker bench on the window wall + counter on the Alex wall
L_Z = 30; L_T = 1.5;
module l_surface() {
  color(top_color()) { pbox(0, 26, 54, RD, L_Z-L_T, L_Z); pbox(26, 88, 96, RD, L_Z-L_T, L_Z); }
  color(METAL) for (p = [[23, 56], [23, 94], [86, 98], [50, 98]]) pbox(p[0]-1, p[0]+1, p[1]-1, p[1]+1, 0, L_Z-L_T);
  // Alex units rolled under (2 × ~26.4W × 18.9D × 26.4H)
  color(ALEX_WHITE) { pbox(1, 19.9, 66, 92.4, 0, 26.4); pbox(36, 62.4, 100.5, 119.4, 0, 26.4); }
  color("#dcdcda") for (i=[1:5]) { pbox(19.9, 20.1, 66.5, 91.9, i*4.3, i*4.3+0.2); pbox(36.5, 61.9, 100.3, 100.5, i*4.3, i*4.3+0.2); }
  // Bambu A1 + AMS Lite on top, at the door end of the counter (T16)
  color("#e8e8e8") pbox(68, 84, 101, 118, L_Z, L_Z+4);
  color(COLOR_INK) pbox(70, 82, 106, 114, L_Z+4, L_Z+5);
  color("#d8d8d8") { pbox(68.5, 70, 108, 112, L_Z+4, L_Z+19); pbox(68.5, 84, 108, 112, L_Z+17, L_Z+19); }
  color("#cfcfcf") pbox(69, 83, 106, 117, L_Z+19, L_Z+21);              // AMS Lite base
  for (i=[0:3]) color(["#ec6a43", "#15807c", "#d7a53a", "#f2efe8"][i])
    at(70.5 + i*3.6, 111.5, L_Z+21) rotate([90,0,0]) translate([0,4,-1.4]) cylinder(d=7.8, h=2.8, $fn=40);
  // maker-bench working objects (soldering station, mat, Gridfinity bins)
  color("#2f6b4f") pbox(3, 22, 66, 90, L_Z, L_Z+0.2);
  color(COLOR_INK) pbox(4, 10, 92, 100, L_Z, L_Z+4);
  color("#c9c3b8") for (j=[0:3]) pbox(4, 9, 102+j*4.2, 105.8+j*4.2, L_Z, L_Z+3);
}

// openGrid: black plate with a 28 mm (1.1") grid of square openings
module opengrid_panel(w, h) {
  pitch = 28/IN; hole = 22/IN;
  difference() {
    cube([w, 0.4, h]);
    for (i=[0:floor(w/pitch)-1], j=[0:floor(h/pitch)-1])
      translate([i*pitch + (pitch-hole)/2, -0.1, j*pitch + (pitch-hole)/2]) cube([hole, 0.6, hole]);
  }
}
module walls_dressing() {
  // Alex wall: openGrid above the counter + gallery objects (T16, T19)
  color(OPENGRID_BLK) at(26, RD - 0.05, 40) translate([0, 0, 0]) opengrid_panel(62, 44);
  // window wall, bench end: openGrid on the wall above the maker bench
  color(OPENGRID_BLK) at(0.05, 54, 40) rotate([0, 0, -90]) opengrid_panel(65.5, 44);
  // gallery objects: hand-made, working things (placeholders)
  for (o = [[30, 48, 6, 4, "#b98552"], [40, 62, 3, 9, "#d7a53a"], [50, 50, 8, 3, "#e8e2d4"], [62, 66, 4, 6, "#8a5410"],
            [72, 52, 5, 5, "#15807c"], [80, 70, 3, 4, "#ec6a43"], [34, 72, 7, 2, "#e8e2d4"]])
    color(o[4]) pbox(o[0], o[0]+o[2], RD-4, RD-0.5, o[1], o[1]+o[3]);
  for (o = [[1, 64, 46, 4, "#c9c3b8"], [1, 80, 58, 5, "#d7a53a"], [1, 96, 50, 3, "#e8e2d4"], [1, 108, 66, 4, "#b98552"]])
    color(o[4]) pbox(0.5, 4, o[1], o[1]+o[3], o[2], o[2]+6);
  // warm LED wall-wash along the top of the Alex wall (T20)
  color(LED_WARM) pbox(0, RW, RD-1.6, RD-0.4, RH-3, RH-2.2);
  // tall storage in the door-wall corner with a dark curtain (T17): 36 wide × 16 deep × 72 tall
  color(METAL) for (y=[80.5, 115.5], x=[91, RW-0.5]) pbox(x-0.5, x+0.5, y-0.5, y+0.5, 0, 72);
  color("#9a9a9a") for (z=[6, 30, 54, 72]) pbox(90.5, RW, 80, 116, z-0.6, z);
  color(CURTAIN_DARK) pbox(89.6, 90.4, 80, 116, 4, 72);
  // shelf above the door (T23) with closed boxes
  color(WHITE_TOP) pbox(RW-10, RW, 33, 80, 94, 95);
  color("#c9c3b8") for (k=[0:3]) pbox(RW-9, RW-1, 35+k*11.2, 44.5+k*11.2, 95, 103);
  // rug ~5×7 (T22)
  color(RUG) pbox(27, 87, 31, 95, 0, 0.3);
}

// ── Scene ────────────────────────────────────────────────────────────────────
module scene() {
  floor_slab();
  if (!HIDE_WINDOW_WALL) window_wall();
  if (!HIDE_DESK_WALL) desk_wall();
  if (!HIDE_ALEX_WALL) alex_wall();
  if (!HIDE_DOOR_WALL) door_wall();
  baseboards();
  closet();
  swings();
  main_desk();
  person();
  bar_rig();
  l_surface();
  walls_dressing();
}

// ── Wide-angle camera emulation ──────────────────────────────────────────────
// OpenSCAD's PNG export has a fixed perspective field of view (~22.5° vertical)
// and no CLI flag to change it. To show what a wider lens sees from the SAME
// eye point, squeeze the scene toward the view axis by CAM_K (lateral and
// vertical offsets ÷ CAM_K, depth unchanged). Under perspective projection this
// is exactly the wider-FOV image of the unsqueezed scene (shading aside).
CAM_K   = 1;            // 1 = no squeeze
CAM_EYE = [0, 0, 0];    // eye point, model frame, inches
CAM_YAW = 0;            // view direction (degrees, model frame, level gaze)

if (CAM_K > 1)
  scale([IN, IN, IN]) translate(CAM_EYE) rotate([0, 0, CAM_YAW]) scale([1, 1/CAM_K, 1/CAM_K])
    rotate([0, 0, -CAM_YAW]) translate(-CAM_EYE) scene();
else
  scale([IN, IN, IN]) scene();
