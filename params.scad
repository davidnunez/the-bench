// ─────────────────────────────────────────────────────────────────────────────
// params.scad — single source of truth: room dims, print scale, colour system
// ─────────────────────────────────────────────────────────────────────────────
//
// LEAF-LEVEL FILE — do not add include <...> or use <...> lines here (ADR-001).
// All constants use UPPER_SNAKE_CASE so consuming files can use lower_case
// locals without accidentally shadowing them (ADR-001 naming convention).
//
// Dimension marker: every numeric constant that represents a real-world
// measurement carries a trailing // ESTIMATED comment. Phase 4 (BFOR-01)
// will replace each with a surveyed value and remove the marker.
//
// Color block: managed by scripts/sync-colors.py — do NOT hand-edit the
// region between the BEGIN/END markers. Regenerate: make sync-colors
// ─────────────────────────────────────────────────────────────────────────────


// ── Room footprint (millimetres, real-world dimensions) ───────────────────────
ROOM_W = 3600;  // room width  (east–west axis)          // ESTIMATED
ROOM_D = 4200;  // room depth  (north–south axis)         // ESTIMATED
ROOM_H = 2400;  // ceiling height above finished floor    // ESTIMATED


// ── Walls ─────────────────────────────────────────────────────────────────────
WALL_T = 150;   // wall thickness                         // ESTIMATED


// ── Door opening (west wall, just north of closet — D-04) ───────────────────
DOOR_W = 900;   // door clear opening width               // ESTIMATED
DOOR_H = 2100;  // door clear opening height              // ESTIMATED
DOOR_X = 400;   // door bottom edge y-position on west wall (from south) // ESTIMATED


// ── Window (east wall — D-04) ────────────────────────────────────────────────
WINDOW_W    = 1200;  // window clear opening width        // ESTIMATED
WINDOW_H    = 1000;  // window clear opening height       // ESTIMATED
WINDOW_SILL = 900;   // sill height above finished floor  // ESTIMATED
WINDOW_X    = 1200;  // window left edge y-pos on east wall (from south) // ESTIMATED


// ── Closet box (SW corner, protruding into room — D-01/D-02) ─────────────────
// GUARD: CLOSET_X >= WALL_T (closet must start at or outside inner west-wall face).
//        CLOSET_Y >= WALL_T (closet must start at or outside inner south-wall face).
//        CLOSET_X + CLOSET_W <= ROOM_W - WALL_T (must not exceed east inner face).
//        CLOSET_Y + CLOSET_D <= ROOM_D - WALL_T (must not exceed north inner face).
CLOSET_W = 1200;  // closet east-west extent (into room)    // ESTIMATED
CLOSET_D =  900;  // closet north-south extent (into room)  // ESTIMATED
CLOSET_H = 2400;  // closet height (full room height)       // ESTIMATED
CLOSET_X =  150;  // closet west edge x (= WALL_T at SW corner) // ESTIMATED
CLOSET_Y =  150;  // closet south edge y (= WALL_T at SW corner) // ESTIMATED


// ── Electrical outlet markers (low-relief, south wall — render-only, ADR note) ─
// GUARD: OUTLET_X must be >= CLOSET_X + CLOSET_W (outlet must be east of closet footprint).
// The closet occupies x ∈ [CLOSET_X, CLOSET_X+CLOSET_W]; the outlet plate must not
// float inside the closet void — it must be on an open section of the south wall.
OUTLET_W = 70;   // outlet plate width                    // ESTIMATED
OUTLET_H = 100;  // outlet plate height                   // ESTIMATED
OUTLET_X = 2600; // first outlet left edge x-position     // ESTIMATED


// ── Floor-level air vent (south wall, low-relief mark — D-06/D-07) ───────────
// GUARD: VENT_X >= CLOSET_X + CLOSET_W  (vent must be east of closet footprint).
//        VENT_X + VENT_W <= ROOM_W - WALL_T (vent must not overshoot east wall).
VENT_W = 300;   // vent cover width                        // ESTIMATED
VENT_H = 100;   // vent cover height (floor-level, small)  // ESTIMATED
VENT_X = 1800;  // vent left-edge x-position (south wall)  // ESTIMATED


// ── Furniture — standing-desk zone ────────────────────────────────────────────
DESK_W = 1600;  // standing desk width (x-axis)                    // ESTIMATED
DESK_D = 750;   // standing desk depth (y-axis)                    // ESTIMATED
DESK_H = 900;   // desk work-surface height                        // ESTIMATED
DESK_X = 1000;  // desk left-edge x position (south side, center-ish) // ESTIMATED
DESK_Y = 150;   // desk front-edge y position (south side: ~WALL_T)  // ESTIMATED


// ── Shelving ───────────────────────────────────────────────────────────────────
SHELF_W = 800;  // shelving unit width                             // ESTIMATED
SHELF_D = 250;  // shelving unit depth (wall-mounted shallow)      // ESTIMATED
SHELF_H = 1800; // shelving unit height                            // ESTIMATED
SHELF_X = 200;  // shelving x position (west side)                 // ESTIMATED
SHELF_Y = 2700; // shelving y position (mid-room)                  // ESTIMATED

// ── IKEA Alex drawer units ─────────────────────────────────────────────────────
// Reference: IKEA Alex 6-drawer W360 × D580 × H700 mm (IKEA.com product page)
ALEX_W  = 360;  // Alex unit width                                // ESTIMATED
ALEX_D  = 580;  // Alex unit depth                                // ESTIMATED
ALEX_H  = 700;  // Alex unit height (6-drawer standard)           // ESTIMATED
ALEX_X  = 2450; // first Alex unit x (north wall)                  // ESTIMATED
ALEX_Y  = 3470; // Alex units y (north wall: ROOM_D-WALL_T-ALEX_D) // ESTIMATED
ALEX_GAP = 90;  // gap between the two Alex units                  // ESTIMATED

// ── Maker / electronics bench ──────────────────────────────────────────────────
MAKER_W = 1800; // maker bench width                               // ESTIMATED
MAKER_D = 700;  // maker bench depth                               // ESTIMATED
MAKER_H = 900;  // maker bench surface height                      // ESTIMATED
MAKER_X = 800;  // maker bench x position (center island)          // ESTIMATED
MAKER_Y = 1900; // maker bench y position (center of room)         // ESTIMATED


// ── Print scale — locked by ADR-002, NOT estimated ───────────────────────────
// Full room footprint at 1:25 → ~144 × 168 mm; fits Bambu A1 (256 × 256 mm).
// Usage: printed_dimension = real_mm * SCALE
SCALE = 1/25;   // doll-house print scale — printed = real_mm * SCALE


// ── Render resolution — development default (ADR-001) ────────────────────────
// Interactive preview and iteration: $fn = 12 (fast, rough facets)
// Committed render artifacts + STL exports: raised to 64 via the Makefile
//   -D '$fn=64' override ONLY — never edit $fn here for render quality.
$fn = 12;


// ── BEGIN GENERATED COLORS — from design-system/tokens.yaml. Do not edit by hand. ──
// Regenerate: make sync-colors
COLOR_PAPER      = "#f5efe2";   // base.paper — background / cream (base tone, no type meaning)
COLOR_INK        = "#1a1820";   // base.ink — structure / near-black (base tone, no type meaning)
COLOR_SURFACE    = "#ede7d5";   // base.surface — card background (base tone, no type meaning)
COLOR_SIGNAL     = "#c63c82";   // type: signal (magenta) — USE ONLY for signal-typed content
COLOR_PROBE      = "#4a2a57";   // type: probe (aubergine) — The Bench identity ink
COLOR_PULSE      = "#e59a7d";   // type: pulse (soft coral)
COLOR_BROADCAST  = "#ec6a43";   // type: broadcast (persimmon)
COLOR_MODULE     = "#d7a53a";   // type: module (amber)
COLOR_CADENCE    = "#8a5410";   // type: cadence (brown)
COLOR_COMPONENT  = "#15807c";   // type: component (teal)
COLOR_SCHEMATIC  = "#2e7d52";   // type: schematic (green)
// reserved/unbound — present but MUST NOT be used until the Board assigns them (ADR-004):
// COLOR_COBALT = "#2f5da8"; COLOR_INDIGO = "#5b53b0";
// ── END GENERATED COLORS ──
