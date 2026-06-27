// ─────────────────────────────────────────────────────────────────────────────
// models/furniture/alex-unit.scad — IKEA Alex 6-drawer unit primitive (solid box, estimated dims)
//
// Architecture: ADR-001 — include <../../params.scad> (never use — `use` makes
// all constants silently undef). No top-level call — always use'd by scene files.
//
// Colors: ADR-004 — COLOR_INK (near-black) for structural furniture geometry.
// No BOSL2: plain cube([w,d,h]) is sufficient for Phase 3 before-state model.
// All default dims carry // ESTIMATED via params.scad; Phase 4 replaces with measured.
// Reference: IKEA Alex 6-drawer W360 × D580 × H700 mm (IKEA.com product page)
// ─────────────────────────────────────────────────────────────────────────────

include <../../params.scad>   // ADR-001: include (NOT use) — exports all constants
                              // TWO levels up: models/furniture/ → models/ → repo root

module alex_unit(
    w = ALEX_W,
    d = ALEX_D,
    h = ALEX_H
) {
    color(COLOR_INK) cube([w, d, h]);
}
// No top-level call — this file is always use'd by scene files (never the root file).
