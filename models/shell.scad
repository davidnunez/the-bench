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
// North wall — window opening (WINDOW_X / WINDOW_SILL / WINDOW_W / WINDOW_H)
// ─────────────────────────────────────────────────────────────────────────────
// PHASE-6-STUB: connector_female is a placeholder; real joinery geometry lands in Phase 6.
module wall_north(connector_female = true) {
    difference() {
        cube([ROOM_W, WALL_T, ROOM_H]);
        // Window opening: translate so the cutout extends through the full wall thickness
        translate([WINDOW_X, -1, WINDOW_SILL])
            cube([WINDOW_W, WALL_T + 2, WINDOW_H]);
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// South wall — door opening (DOOR_X / DOOR_W / DOOR_H)
// ─────────────────────────────────────────────────────────────────────────────
// PHASE-6-STUB: connector_female is a placeholder; real joinery geometry lands in Phase 6.
module wall_south(connector_female = true) {
    difference() {
        cube([ROOM_W, WALL_T, ROOM_H]);
        // Door opening: runs from floor (z=0) up to DOOR_H
        translate([DOOR_X, -1, 0])
            cube([DOOR_W, WALL_T + 2, DOOR_H]);
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// East wall — plain slab
// ─────────────────────────────────────────────────────────────────────────────
// PHASE-6-STUB: connector_female is a placeholder; real joinery geometry lands in Phase 6.
module wall_east(connector_female = true) {
    cube([WALL_T, ROOM_D, ROOM_H]);
}

// ─────────────────────────────────────────────────────────────────────────────
// West wall — plain slab
// ─────────────────────────────────────────────────────────────────────────────
// PHASE-6-STUB: connector_female is a placeholder; real joinery geometry lands in Phase 6.
module wall_west(connector_female = true) {
    cube([WALL_T, ROOM_D, ROOM_H]);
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
// Room assembly — top-level compositor
// ─────────────────────────────────────────────────────────────────────────────
module room() {
    // Floor slab: base tone COLOR_SURFACE (ADR-004 — NOT a type ink)
    color(COLOR_SURFACE) floor_base();

    // Four walls: base tone COLOR_PAPER / cream (ADR-004 — base tone, semantics-safe)
    color(COLOR_PAPER) {
        wall_south();                                       // south wall at y=0
        translate([0, ROOM_D - WALL_T, 0]) wall_north();  // north wall
        wall_west();                                        // west wall at x=0
        translate([ROOM_W - WALL_T, 0, 0]) wall_east();   // east wall
    }

    // Outlet mark: base tone COLOR_INK (near-black) — render-only annotation
    // Positioned on interior face of south wall (ADR-004 — base tone, no type meaning)
    color(COLOR_INK)
        translate([OUTLET_X, WALL_T, OUTLET_SILL_Z])
            outlet_mark();
}

// Top-level call: renders directly in Phase 2; silently ignored when `use`d in Phase 3.
room();
