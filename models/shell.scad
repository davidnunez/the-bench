// ─────────────────────────────────────────────────────────────────────────────
// models/shell.scad — composable room shell (floor base + four swappable walls)
//
// Architecture: ADR-003 — floor_base() + per-wall modules; connector_female stub
// filled in Phase 6. Never a monolithic polygon-wall approach (ADR-003 anti-pattern).
//
// Include: ADR-001 — first line is `include <../params.scad>` (never use —
// `use` makes all constants silently undef).
//
// Colors: ADR-004 — base tones only (COLOR_SURFACE/COLOR_PAPER/COLOR_INK).
// Never a type-ink constant on the v1 shell (type inks carry Signal Path meaning).
//
// No BOSL2, no library dependencies — pure cube + difference() (v1 scope).
// No hardcoded dimensions — all geometry references params.scad constants.
// ─────────────────────────────────────────────────────────────────────────────

include <../params.scad>   // ADR-001: include (NOT use) — exports all constants

// ─────────────────────────────────────────────────────────────────────────────
// Floor base
// ─────────────────────────────────────────────────────────────────────────────
module floor_base() {
    // Room footprint slab: ROOM_W × ROOM_D, WALL_T thick.
    // Serves as the reference plane all wall panels mount to (ADR-003).
    cube([ROOM_W, ROOM_D, WALL_T]);
}

// ─────────────────────────────────────────────────────────────────────────────
// North wall — plain slab (window moved to east wall — D-04)
// ─────────────────────────────────────────────────────────────────────────────
// PHASE-6-STUB: connector_female is a placeholder; real joinery geometry lands in Phase 6.
module wall_north(connector_female = true) {
    cube([ROOM_W, WALL_T, ROOM_H]);
}

// ─────────────────────────────────────────────────────────────────────────────
// South wall — plain slab (door moved to west wall — D-04)
// ─────────────────────────────────────────────────────────────────────────────
// PHASE-6-STUB: connector_female is a placeholder; real joinery geometry lands in Phase 6.
module wall_south(connector_female = true) {
    cube([ROOM_W, WALL_T, ROOM_H]);
}

// ─────────────────────────────────────────────────────────────────────────────
// East wall — window opening (WINDOW_X / WINDOW_SILL / WINDOW_W / WINDOW_H)
// CRITICAL AXIS NOTE: wall_east uses cube([WALL_T, ROOM_D, ROOM_H]).
// Cutouts use y-position and pierce on the x-axis: translate([-1, WINDOW_X, ...])
// ─────────────────────────────────────────────────────────────────────────────
// PHASE-6-STUB: connector_female is a placeholder; real joinery geometry lands in Phase 6.
module wall_east(connector_female = true) {
    difference() {
        cube([WALL_T, ROOM_D, ROOM_H]);
        // Window opening: WINDOW_X is y-pos from south end of east wall (D-04/D-14)
        translate([-1, WINDOW_X, WINDOW_SILL])
            cube([WALL_T + 2, WINDOW_W, WINDOW_H]);
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// West wall — door opening (DOOR_X / DOOR_W / DOOR_H)
// CRITICAL AXIS NOTE: wall_west uses cube([WALL_T, ROOM_D, ROOM_H]).
// Cutouts use y-position and pierce on the x-axis: translate([-1, DOOR_X, ...])
// ─────────────────────────────────────────────────────────────────────────────
// PHASE-6-STUB: connector_female is a placeholder; real joinery geometry lands in Phase 6.
module wall_west(connector_female = true) {
    difference() {
        cube([WALL_T, ROOM_D, ROOM_H]);
        // Door opening: DOOR_X is y-pos from south end of west wall (D-04/D-14)
        translate([-1, DOOR_X, 0])
            cube([WALL_T + 2, DOOR_W, DOOR_H]);
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// Outlet mark — render-only annotation
// ─────────────────────────────────────────────────────────────────────────────
// Low-relief protrusion on interior face of south wall, driven by OUTLET_W / OUTLET_H /
// OUTLET_X from params.scad. OUTLET_SILL_Z is a render-only default (not in params.scad).
// Phase 4 will update OUTLET_X to the measured position; Phase 5 may add more outlets.
OUTLET_SILL_Z = 300;   // outlet sill height above finished floor — render-only, not estimated
OUTLET_DEPTH  = 5;     // low-relief protrusion depth (render-only annotation)

module outlet_mark() {
    cube([OUTLET_W, OUTLET_DEPTH, OUTLET_H]);
}

// ─────────────────────────────────────────────────────────────────────────────
// Vent mark — render-only annotation
// ─────────────────────────────────────────────────────────────────────────────
// Low-relief floor-level mark on interior face of south wall (D-06/D-07).
// VENT_SILL_Z and VENT_DEPTH are render-only inline constants; NOT in params.scad.
VENT_SILL_Z = 0;    // floor-level vent sill (render-only, not estimated)
VENT_DEPTH  = 5;    // relief protrusion depth — matches OUTLET_DEPTH convention

module vent_mark() {
    cube([VENT_W, VENT_DEPTH, VENT_H]);
}

// ─────────────────────────────────────────────────────────────────────────────
// Closet block — additive solid at SW corner
// ─────────────────────────────────────────────────────────────────────────────
// Solid rectangular volume protruding into room at SW corner (D-01/D-02/D-03).
// ADR-003: added interior block module, NOT a wall cutout or monolithic polygon.
// ADR-004: COLOR_SURFACE (card background base tone) — same as floor for visual continuity.
module closet_block(
    w = CLOSET_W,
    d = CLOSET_D,
    h = CLOSET_H
) {
    color(COLOR_SURFACE) cube([w, d, h]);
}

// ─────────────────────────────────────────────────────────────────────────────
// Room assembly — top-level compositor
// ─────────────────────────────────────────────────────────────────────────────
module room() {
    // Floor slab: base tone COLOR_SURFACE (ADR-004 — NOT a type ink)
    color(COLOR_SURFACE) floor_base();

    // Four walls: base tone COLOR_PAPER / cream (ADR-004 — base tone, semantics-safe)
    color(COLOR_PAPER) {
        wall_south();                                       // south wall at y=0 (plain slab)
        translate([0, ROOM_D - WALL_T, 0]) wall_north();  // north wall (plain slab)
        wall_west();                                        // west wall at x=0 (door cutout)
        translate([ROOM_W - WALL_T, 0, 0]) wall_east();   // east wall (window cutout)
    }

    // Outlet mark: base tone COLOR_INK (near-black) — render-only annotation
    // Positioned on interior face of south wall (ADR-004 — base tone, no type meaning)
    color(COLOR_INK)
        translate([OUTLET_X, WALL_T, OUTLET_SILL_Z])
            outlet_mark();

    // Closet block at SW corner: x=CLOSET_X (from west wall), y=CLOSET_Y (from south wall), on floor
    // GUARD: CLOSET_X >= WALL_T; CLOSET_Y >= WALL_T (closet must not overlap walls)
    translate([CLOSET_X, CLOSET_Y, WALL_T])
        closet_block();

    // Vent mark: south wall interior face, floor-level (VENT_SILL_Z=0)
    // Placement follows outlet_mark() convention: translate([X, WALL_T, SILL_Z])
    color(COLOR_INK)
        translate([VENT_X, WALL_T, VENT_SILL_Z])
            vent_mark();
}

// Top-level call: renders directly in Phase 2; silently ignored when `use`d in Phase 3.
room();
