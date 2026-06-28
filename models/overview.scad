// ─────────────────────────────────────────────────────────────────────────────
// models/overview.scad — Phase 3 full-scene assembly: room shell + furniture
//
// Architecture: ADR-001 — include <../params.scad> for constants;
// use <filename.scad> for all module files (never include module files).
// ADR-004 — all color() calls in furniture modules use base tones only.
// Top-level scene() call renders directly; silently ignored when use'd.
// ─────────────────────────────────────────────────────────────────────────────

include <../params.scad>             // ADR-001: include (NOT use) — exports all constants
                                     // ONE level up: models/ → repo root
use <shell.scad>                     // imports room() — top-level room() call IGNORED
use <furniture/desk.scad>            // imports standing_desk()
use <furniture/alex-unit.scad>       // imports alex_unit()
use <furniture/maker-bench.scad>     // imports maker_bench()
use <furniture/shelving.scad>        // imports shelving_unit()

// ─────────────────────────────────────────────────────────────────────────────
// Door swing arc — render-only annotation
// ─────────────────────────────────────────────────────────────────────────────
// Thin floor-disc quarter-circle marking the door sweep on the west wall.
// Door opens eastward (+x) from the south jamb (closest to closet).
// ADR-004: COLOR_INK at 0.25 alpha — semi-transparent base-tone annotation.
// ADR-002 note: arc_ring < 1mm printed at 1:25 — visual only, not structural.
module door_swing_arc(door_w = DOOR_W, arc_ring = 25) {
    color(COLOR_INK, 0.25)
    linear_extrude(height = WALL_T / 3)
    difference() {
        circle(r = door_w);
        circle(r = door_w - arc_ring);
        // Clip: retain only NE quadrant relative to hinge (x>=0, y>=0)
        // SW quadrant (through wall): x<0
        translate([-door_w*2, -door_w*2]) square([door_w*2, door_w*2]);
        // SE quadrant: y<0
        translate([0, -door_w*2]) square([door_w*2, door_w*2]);
    }
}

module scene() {
    room();    // shell: walls, floor, closet, vent, outlet

    // Standing desk — south side, center-ish (as-is layout D-04/D-08)
    translate([DESK_X, DESK_Y, WALL_T])
        standing_desk();

    // Two Alex units — against north wall (as-is layout D-04/D-08)
    translate([ALEX_X, ALEX_Y, WALL_T])
        alex_unit();
    translate([ALEX_X + ALEX_W + ALEX_GAP, ALEX_Y, WALL_T])
        alex_unit();

    // Maker / electronics bench — free-standing island in the room centre
    translate([MAKER_X, MAKER_Y, WALL_T])
        maker_bench();

    // Shelving — west side, interior
    translate([SHELF_X, SHELF_Y, WALL_T])
        shelving_unit();

    // Door swing arc: hinge at inner west-wall face, south jamb of door opening
    // Render-only annotation; placed at floor level (z=WALL_T)
    translate([WALL_T, DOOR_X, WALL_T])
        door_swing_arc();
}

scene();   // top-level: renders directly; silently ignored when use'd
