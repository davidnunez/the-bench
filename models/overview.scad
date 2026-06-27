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

module scene() {
    room();    // shell: walls, floor, door, window, outlet

    // Standing desk — against north wall, west side (under window run)
    translate([DESK_X, DESK_Y, WALL_T])
        standing_desk();

    // Two Alex units — against north wall, east of the window
    translate([ALEX_X, ALEX_Y, WALL_T])
        alex_unit();
    translate([ALEX_X + ALEX_W + ALEX_GAP, ALEX_Y, WALL_T])
        alex_unit();

    // Maker / electronics bench — free-standing island in the room centre
    translate([MAKER_X, MAKER_Y, WALL_T])
        maker_bench();

    // Shelving — west side, between the bench and the desk run
    translate([SHELF_X, SHELF_Y, WALL_T])
        shelving_unit();
}

scene();   // top-level: renders directly; silently ignored when use'd
