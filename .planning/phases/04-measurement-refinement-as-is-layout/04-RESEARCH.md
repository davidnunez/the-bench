# Phase 4: Measurement Refinement + As-Is Layout — Research

**Researched:** 2026-06-27
**Domain:** OpenSCAD parametric modeling — dimension replacement, orientation correction, new geometry modules
**Confidence:** HIGH (all findings from direct codebase inspection + running tools; no external library research needed)

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Closet geometry:**
- D-01: Closet is a solid rectangular volume protruding into the room at SW corner — NOT an alcove.
- D-02: Model via wall-segment/block modules (`closet_block()` + `CLOSET_W/D/H/X/Y` params). Never collapse into a monolithic polygon (ADR-003 anti-pattern).
- D-03: An L-shaped/protruding footprint is represented by an added interior block module, not by abandoning modular-walls.

**Orientation correction (not just a resize):**
- D-04: Door → west wall (with swing arc), just north of closet. Window → east wall. Air vent → south wall, floor-level. Alex → north wall. Desk → south side, center-ish. (Current model: door=south, window=north — both must flip.)
- D-05: Reorient `shell.scad` wall modules and door/window cutouts to new host walls AND apply measured dimensions — both in one pass.

**Vents and outlets as physical locators:**
- D-06: Air vent (south wall, floor-level) AND electrical outlets are modeled as low-relief physical marks on the shell, extending the existing `outlet_mark()` pattern. Must survive STL export and be visible on the printed dollhouse shell.
- D-07: Add `VENT_*` params for vent locator. Vent/outlet positions matter (unlike furniture positions).

**Furniture: accurately sized, positions approximate:**
- D-08: Furniture positions approximate (nearest ~50mm). Priority is correct sizing from measurement.
- D-09: Each furniture item stays a standalone modular module for later standalone printing (Phase 6). Phase 4 only ensures correct dimensions + modularity.
- D-10: Relaxes ROADMAP success criterion #3 — furniture POSITIONS approximate, furniture SIZES accurate, vent + outlet locations accurate. Verifier must NOT fail on imprecise furniture placement.

**Measurement workflow:**
- D-11: Generate a grouped measurement worksheet/checklist covering every `// ESTIMATED` marker.
- D-12: Reconcile against sketch/photos; flag anything that looks off before finalizing.
- D-13: Single update pass replaces every `// ESTIMATED`. Verification gate: `grep -c "// ESTIMATED" params.scad` must return 0.

**Guards:**
- D-14: Prefer measured literal positions over derived formulas (simplifies reorientation). Preserve the principle that openings/outlets/vents must sit on solid wall, never float in void. Re-derive guards for new wall assignments.

### Claude's Discretion
- Exact module/param naming, worksheet file format and location.
- Whether to keep any derived formulas vs. literal values (lean literal given D-08/D-14).
- Render camera tuning for the reoriented room; `$fn` stays per ADR-001 (Makefile override).
- Closet color tone (base tones only per ADR-004).

### Deferred Ideas (OUT OF SCOPE)
- Standalone furniture STL export + physical print mechanics — Phase 6 (DOLL-01/DOLL-02).
- Three-mode zone annotations — Phase 5 (BFOR-03).
- Equipment/inventory YAML manifest — Phase 5 (BFOR-04).
- Enumerating every outlet/radiator beyond what is measured as-is now.
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| BFOR-01 | Room is measured and all estimated `params.scad` values replaced with real measurements (single, non-blocking measurement refinement) | Direct codebase inspection: 35 ESTIMATED params confirmed by `check-estimated.py`; measurement worksheet structure documented; gate-inversion for `check-estimated.py` is the Phase 4 Makefile deliverable |
| BFOR-02 | Room modeled as-is with current furniture layout | Wall-module reassignment patterns documented; `closet_block()` module pattern specified; `vent_mark()` extension of `outlet_mark()` pattern specified; overview.scad update strategy documented |
</phase_requirements>

---

## Summary

Phase 4 is a pure OpenSCAD model-editing phase with one human gate (the physical measurement). No new external tools or libraries are required — the toolchain (`openscad@snapshot 2026.06.12`, BOSL2, Python 3, GNU Make) is fully installed and the render pipeline (`make renders`) is confirmed working.

The work divides into three sequential concerns: (1) a measurement pass, guided by a pre-generated worksheet, that replaces 35 `// ESTIMATED` markers in `params.scad` with real values and adds ~9 new params for the closet and vent; (2) structural changes to `models/shell.scad` that reorient the door opening from the south wall to the west wall, the window opening from the north wall to the east wall, add a `closet_block()` interior solid module, and extend `outlet_mark()` with a `vent_mark()` for the south-wall floor-level vent; and (3) updates to `models/overview.scad` to place the closet block and vent mark in the scene, and approximate furniture repositioning to match the sketch.

A critical non-obvious deliverable: the existing `check-estimated.py` script and its Makefile gate (`verify: check-estimated`) assert that ALL numeric dimensions HAVE `// ESTIMATED`. After Phase 4 removes all markers, this gate will fail with 35 "missing // ESTIMATED" errors. Phase 4 must invert or replace this gate with a `check-measured` target that asserts ZERO `// ESTIMATED` markers remain.

**Primary recommendation:** Execute in this order — (a) generate worksheet, (b) add new param stubs for CLOSET/VENT with placeholder values, (c) draft shell.scad changes with the new module structure, (d) checkpoint for human measurement, (e) fill in measured values, (f) make renders, (g) verify gate.

---

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Room dimension parameters | `params.scad` (leaf) | — | Single source of truth per ADR-001; all consuming files `include` it |
| Wall shell geometry | `models/shell.scad` | `params.scad` | per-wall modules per ADR-003; closet_block and vent_mark belong here |
| Scene assembly | `models/overview.scad` | `models/shell.scad`, `models/furniture/*.scad` | compositor calls room() + all furniture modules; furniture positions updated here |
| Furniture geometry | `models/furniture/*.scad` | `params.scad` | standalone modules; Phase 4 only updates W/D/H params, approximate X/Y in overview.scad |
| Measurement worksheet | standalone file (e.g. `docs/measurement-worksheet.md`) | — | human-facing checklist; not part of build pipeline |
| Verification gate | `Makefile` (check-measured target) | `scripts/check-estimated.py` (inverted or replaced) | the gate proving no ESTIMATED markers survive must be a Makefile target |
| Render proof | `renders/*.png` (committed) | `Makefile` renders target | git diff on these files is the observable success criterion |

---

## Standard Stack

No new libraries or packages in Phase 4. All tools are present and confirmed working.

| Tool | Version | Role | Status |
|------|---------|------|--------|
| OpenSCAD (snapshot) | 2026.06.12 | CAD engine; headless render via Makefile | INSTALLED [VERIFIED: `openscad --version`] |
| Python 3 | 3.14.6 | `check-estimated.py`, `sync-colors.py` | INSTALLED [VERIFIED: `python3 --version`] |
| GNU Make | system | Build pipeline orchestration | INSTALLED |
| git | 2.50.1 | Commit rendered PNGs as visual proof | INSTALLED |
| Node 22 | 22.23.0 | npm wrappers if needed | INSTALLED (not needed for Phase 4) |

**Installation:** None required.

---

## Package Legitimacy Audit

Not applicable — Phase 4 installs no external packages.

---

## Architecture Patterns

### System Architecture Diagram

```
params.scad (35 ESTIMATED → 0 ESTIMATED)
    + CLOSET_W/D/H/X/Y (new)
    + VENT_W/H/X (new)
    + DOOR_X comment updated (now = y-pos on west wall)
    + WINDOW_X comment updated (now = y-pos on east wall)
           │
           │ include <../params.scad>
           ▼
models/shell.scad
    wall_west()   ← door cutout MOVED HERE from wall_south()
    wall_south()  ← plain slab (door gone; vent_mark added in room())
    wall_east()   ← window cutout MOVED HERE from wall_north()
    wall_north()  ← plain slab (window gone)
    closet_block()  NEW interior solid (SW corner)
    vent_mark()   NEW extend outlet_mark() pattern
    outlet_mark() UNCHANGED (position updated by OUTLET_X measurement)
    room()        compositor: updated to include closet_block, vent_mark, door_swing_arc
           │
           │ use <shell.scad>, use <furniture/*.scad>
           ▼
models/overview.scad
    scene()       updated furniture positions to approximate as-is
           │
           │ openscad --render --backend Manifold
           ▼
renders/floor-plan.png    ← git diff = visual proof (success criterion #2)
renders/perspective.png   ← git diff = visual proof
```

### Recommended Project Structure

No structural additions required beyond:
```
docs/
└── measurement-worksheet.md  # human-facing checklist (new; not in build pipeline)
```

---

### Pattern 1: Wall Cutout Reorientation (door south→west, window north→east)

**What:** Move the door `difference()` cutout from `wall_south()` to `wall_west()`, and the window cutout from `wall_north()` to `wall_east()`. The cutout geometry is identical in structure but the axes it references differ.

**Key axis mapping:** In the current model, x is east-west and y is north-south. `wall_south/north` are `cube([ROOM_W, WALL_T, ROOM_H])` — their cutouts use x-position. `wall_west/east` are `cube([WALL_T, ROOM_D, ROOM_H])` — their cutouts use **y-position**.

So `DOOR_X` (currently "door left edge x-position on south wall") must be reinterpreted as the door's y-position on the west wall (distance from south end going north). The param name can stay `DOOR_X` with an updated comment, OR be renamed for clarity. D-14 says lean literal; a rename like `DOOR_POS` works too — planner's call.

**Before (current `wall_south`):**
```openscad
// Source: models/shell.scad (inspected 2026-06-27)
module wall_south(connector_female = true) {
    difference() {
        cube([ROOM_W, WALL_T, ROOM_H]);
        translate([DOOR_X, -1, 0])
            cube([DOOR_W, WALL_T + 2, DOOR_H]);
    }
}
```

**After (new `wall_west` with door):**
```openscad
// door opening on west wall: runs floor-to-DOOR_H, positioned at y=DOOR_X along wall
module wall_west(connector_female = true) {
    difference() {
        cube([WALL_T, ROOM_D, ROOM_H]);
        translate([-1, DOOR_X, 0])          // DOOR_X now = y-pos from south end
            cube([WALL_T + 2, DOOR_W, DOOR_H]);
    }
}

// south wall becomes plain slab
module wall_south(connector_female = true) {
    cube([ROOM_W, WALL_T, ROOM_H]);
}
```

**After (new `wall_east` with window):**
```openscad
// window on east wall: cutout runs at y=WINDOW_X along wall
module wall_east(connector_female = true) {
    difference() {
        cube([WALL_T, ROOM_D, ROOM_H]);
        translate([-1, WINDOW_X, WINDOW_SILL])   // WINDOW_X now = y-pos from south end
            cube([WALL_T + 2, WINDOW_W, WINDOW_H]);
    }
}

// north wall becomes plain slab
module wall_north(connector_female = true) {
    cube([ROOM_W, WALL_T, ROOM_H]);
}
```

**Guard re-derivation (D-14):** The old guard on OUTLET_X ("must not be inside door void [DOOR_X, DOOR_X+DOOR_W] on south wall") no longer applies — door moved to west wall. New outlet guard: `OUTLET_X` must not be inside the closet footprint x-range `[WALL_T, WALL_T + CLOSET_W]`. Document as inline comment in params.scad.

---

### Pattern 2: Interior Protrusion Module — `closet_block()`

**What:** A solid rectangular volume added to the room interior at SW corner, NOT a wall cutout. It sits on the floor slab (z=WALL_T) and touches the inner faces of both the west wall (x=WALL_T) and south wall (y=WALL_T).

**Why not an alcove:** An alcove would be a `difference()` cut from a wall, removing material. The closet is the opposite — it ADD material to the room interior, reducing the open floor area. This is consistent with D-01 and D-03.

**Module pattern (extends ADR-003):**
```openscad
// Source: inferred from outlet_mark() pattern + ADR-003 (2026-06-27)
module closet_block(
    w = CLOSET_W,    // east-west extent (measured)
    d = CLOSET_D,    // north-south extent (measured)
    h = CLOSET_H     // height (likely full ceiling height, or slightly less)
) {
    // Base tones only (ADR-004); COLOR_SURFACE same as floor for visual continuity
    color(COLOR_SURFACE) cube([w, d, h]);
}
```

**Placement in `room()` compositor:**
```openscad
// Closet block at SW corner: inner west-wall face × inner south-wall face, on floor
color(COLOR_SURFACE)
    translate([CLOSET_X, CLOSET_Y, WALL_T])
        closet_block();
```

Where `CLOSET_X = WALL_T` and `CLOSET_Y = WALL_T` if the closet sits flush against both corner walls (most likely), but D-14 says use literal measured params. If the closet faces are the inner wall faces (no gap), the measured CLOSET_X will simply equal WALL_T.

**Two interior faces of the closet are "room-facing":** the north face (y = CLOSET_Y + CLOSET_D) and the east face (x = CLOSET_X + CLOSET_W). These are the sides visible from inside the room. The other two sides are hidden behind/inside the walls.

**Color choice:** D-14 says "base tones only." `COLOR_SURFACE` (card background) is used for the floor slab, making the closet block a slightly different tone (`COLOR_PAPER` = cream/walls) could differentiate it. Planner's call — both are ADR-004 compliant.

---

### Pattern 3: Vent Mark — Extending `outlet_mark()`

**What:** A low-relief protrusion on the interior face of the south wall at floor level, representing the air vent. Extends `outlet_mark()` in shape and depth convention.

**Vent is on south wall (confirmed D-06):** The south wall interior face is at y=WALL_T (after reorientation it remains a plain slab with no cutout, just the low-relief marks).

**The relief direction:** `outlet_mark()` is `cube([OUTLET_W, OUTLET_DEPTH, OUTLET_H])` and placed at `translate([OUTLET_X, WALL_T, OUTLET_SILL_Z])`. The cube's y-extent is `OUTLET_DEPTH=5` which protrudes in the +y direction (into the room). This is correct for the south wall interior face. The vent mark follows the same pattern.

**Module pattern:**
```openscad
// Vent mark — floor-level low-relief mark on south wall interior face
// VENT_SILL_Z = 0 (floor-level) — render-only inline constant, not in params.scad
// VENT_DEPTH = 5 — same relief convention as OUTLET_DEPTH; inline constant in shell.scad
VENT_SILL_Z = 0;     // floor-level vent sill
VENT_DEPTH  = 5;     // relief protrusion depth (matches OUTLET_DEPTH convention)

module vent_mark() {
    cube([VENT_W, VENT_DEPTH, VENT_H]);
}
```

**Placement in `room()` compositor:**
```openscad
// Vent mark: south wall interior face, floor-level
color(COLOR_INK)
    translate([VENT_X, WALL_T, VENT_SILL_Z])
        vent_mark();
```

**Important:** `VENT_SILL_Z` and `VENT_DEPTH` are render-only inline constants and stay in `shell.scad`, NOT in `params.scad`. This matches the established convention for `OUTLET_SILL_Z` and `OUTLET_DEPTH` (confirmed in STATE.md decision log).

---

### Pattern 4: Door Swing Arc (Render-Only Annotation)

**What:** A thin floor-level quarter-circle arc indicating the door swing direction. Render-only; not a structural feature for Phase 4 (STL export is Phase 6).

**Door on west wall, opens eastward (into room):** The hinge is at one jamb (north or south — determined from measurement and sketch). Looking at the sketch, the arc shows the door swings counterclockwise (hinge at the side closest to the south wall). This means hinge at south jamb of the door opening.

**OpenSCAD pattern:**
```openscad
// Source: standard OpenSCAD arc pattern (ASSUMED — well-known idiom)
// Thin floor slab, rendered in a semi-transparent base tone
module door_swing_arc(door_w = DOOR_W, arc_ring = 25) {
    color(COLOR_INK, 0.25)
    linear_extrude(height = WALL_T / 3)    // thin floor disc
    difference() {
        circle(r = door_w);
        circle(r = door_w - arc_ring);     // ring = arc band only
        // clip to NE quadrant (door hinged at south jamb, opens east then north)
        translate([-door_w*2, -door_w*2]) square([door_w*2, door_w*2]);  // SW
        translate([0, -door_w*2]) square([door_w*2, door_w*2]);          // SE
    }
}
```

**Placement in `room()` compositor** (hinge at south jamb of west wall door):
```openscad
// Door swing arc: hinge at [WALL_T, DOOR_X, WALL_T]
// (inner west wall face, south edge of door opening, floor level)
translate([WALL_T, DOOR_X, WALL_T])
    door_swing_arc();
```

**Scale note:** At 1:25 the arc ring `25mm` real = 1mm printed — below printable minimum per ADR-002. The arc is render-only annotation in Phase 4; Phase 6 STL will decide whether to include it.

---

### Pattern 5: New params.scad Additions

**New params for the closet (all ESTIMATED until measured):**
```openscad
// ── Closet box (SW corner, protruding into room — D-01/D-02) ──────────────────
CLOSET_W = 1200;  // closet east-west extent (into room)    // ESTIMATED
CLOSET_D =  900;  // closet north-south extent (into room)  // ESTIMATED
CLOSET_H = 2400;  // closet height (full room height)       // ESTIMATED
CLOSET_X =  150;  // closet west edge x (= WALL_T at corner) // ESTIMATED
CLOSET_Y =  150;  // closet south edge y (= WALL_T at corner) // ESTIMATED
```

**New params for the vent locator (all ESTIMATED until measured):**
```openscad
// ── Floor-level air vent (south wall, low-relief mark — D-06/D-07) ────────────
// GUARD: VENT_X must be outside the closet x-footprint [CLOSET_X, CLOSET_X+CLOSET_W].
VENT_W = 300;   // vent cover width                        // ESTIMATED
VENT_H = 100;   // vent cover height (floor-level, small)  // ESTIMATED
VENT_X = 1800;  // vent left-edge x-position (south wall)  // ESTIMATED
```

**Door/window param comments updated (same names, corrected semantics):**
```openscad
DOOR_X = 400;   // door bottom edge y-position on west wall (from south) // ESTIMATED
WINDOW_X = 1200; // window left edge y-position on east wall (from south) // ESTIMATED
```

---

### Pattern 6: Makefile Gate Inversion

**Critical finding:** `make verify` calls `check-estimated` which asserts that ALL numeric dimension constants in `params.scad` HAVE `// ESTIMATED`. After Phase 4 removes all markers, `make verify` will FAIL with 35 "missing // ESTIMATED" errors.

**Solution — replace with a `check-measured` target:**

```makefile
# ── check-measured ────────────────────────────────────────────────────────────
# Phase 4 gate: assert ZERO // ESTIMATED markers remain in params.scad.
# Replaces check-estimated in the verify pipeline after Phase 4.
check-measured:
	@echo "── check-measured: ESTIMATED-marker cleared gate ────────────────────────"
	@count=$$(grep -c "// ESTIMATED" params.scad 2>/dev/null || echo 0); \
	 test $$count -eq 0 || { echo "FAIL: $$count // ESTIMATED markers remain in params.scad"; exit 1; }
	@echo "── check-measured: PASSED (0 ESTIMATED markers remain) ─────────────────"

# Update verify to use check-measured instead of check-estimated
verify: check-measured
```

`check-estimated.py` can remain in `scripts/` for historical record but is removed from the build pipeline. Or optionally the script can be updated to invert its assertion.

---

### Pattern 7: overview.scad Furniture Position Approximation

The current `overview.scad` compositor places furniture with the old orientation (door south, window north). After reorientation:

- **Alex units** → north wall. Current ALEX_X/ALEX_Y are north-wall positions — review that the y-coordinate puts them against the north wall (`y ≈ ROOM_D - WALL_T - ALEX_D`). Position will be updated to measured approximate location.
- **Desk** → south side, center. Currently desk is placed near north wall (DESK_Y=3300). This needs to move to south-ish (`DESK_Y ≈ WALL_T + some offset`).
- **Maker bench** → center island (existing MAKER_X/MAKER_Y). Approximate position reviewed from sketch.
- **Shelving** → position updated from measurement.

D-08 says furniture positions are approximate (nearest ~50mm), so the planner should assign positions from the measurement worksheet's approximate zone readings, not require sub-centimeter precision.

---

### Anti-Patterns to Avoid

- **Monolithic polygon for the closet (ADR-003 anti-pattern):** Never collapse the room + closet into a single `polygon()` passed to `linear_extrude`. The closet is a separate `closet_block()` module added in the room compositor.
- **`use <params.scad>` for consuming files (ADR-001 anti-pattern):** Every `.scad` that needs the new CLOSET_* and VENT_* params must already be using `include <params.scad>` (they all are — verified). Do not introduce any `use <params.scad>` call.
- **Hand-editing the COLOR_* block in params.scad:** Managed by `scripts/sync-colors.py`. The measurement pass must not touch the BEGIN/END GENERATED COLORS region.
- **Using `make check-estimated` to gate success post-Phase-4:** The old gate inverts. `grep -c "// ESTIMATED" params.scad == 0` is the correct Phase 4 success check.
- **Deriving closet position from formulas:** D-14 says prefer literal measured values. Use `CLOSET_X = <measured value>` directly rather than `CLOSET_X = WALL_T` even if the measured value happens to equal WALL_T.
- **Placing vent_mark or outlet_mark on walls where door/window cutout exists:** Guard: marks must only appear on solid wall areas (no floating marks in voids).

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Headless rendering | Custom render script | Existing `make renders` Makefile target | Already works end-to-end with F6/Manifold gate and facet-count assertion |
| Color token sync | Manual color editing in params.scad | `make sync-colors` / `scripts/sync-colors.py` | The GENERATED COLORS block is managed — hand edits get overwritten |
| Wall cutout geometry | New custom wall module from scratch | Extend existing `wall_west()` / `wall_east()` with `difference()` block (same pattern as existing `wall_south()` / `wall_north()`) | Structural refactor not needed — just reassign cutout to correct module |
| Interior solid geometry | 3D polygon / boolean subtraction from walls | Simple `cube([w,d,h])` in `closet_block()`, placed in compositor | The closet is additive, not subtractive — the simplest possible geometry |
| Vent annotation | Custom SVG overlay or label | Extend `outlet_mark()` → `vent_mark()`, same cube pattern, same OUTLET_DEPTH convention | Pattern already established and tested in Phase 2/3 |
| Measurement tracking | External app or spreadsheet | A `docs/measurement-worksheet.md` file committed to the repo | Keeps the measurement record in git; matches the "space as code" ethos |

---

## Existing Code State (Verified by Inspection)

### params.scad — 35 ESTIMATED dimensions confirmed
```
[VERIFIED by `python3 scripts/check-estimated.py` returning "PASSED: 35 dimensions all marked // ESTIMATED"]

No CLOSET_* or VENT_* params exist yet — all new for Phase 4.

The grep count "36" cited in the objective is a red herring — grep -c "// ESTIMATED" also
counts the HEADER COMMENT LINE ("Phase 4 (BFOR-01) will replace each..."). The actual
DIMENSION count is 35, as confirmed by check-estimated.py which skips comment-only lines.
```

### shell.scad — current door/window positions
```
wall_south() — HAS door cutout at [DOOR_X, y, z]   → Phase 4: become plain slab
wall_north() — HAS window cutout at [WINDOW_X, y, z] → Phase 4: become plain slab
wall_west()  — plain slab                            → Phase 4: add door cutout
wall_east()  — plain slab                            → Phase 4: add window cutout
outlet_mark() — established pattern to extend for vent_mark()
room()  — compositor; needs closet_block + vent_mark + door_swing_arc additions
```

### overview.scad — furniture positions need update
```
Furniture placements use DESK_X/Y, ALEX_X/Y, MAKER_X/Y, SHELF_X/Y from params.scad.
After params are measured and corrected, these positions are re-derived from measurements.
No structural change to overview.scad module/include pattern needed.
```

### Render pipeline — confirmed working
```
[VERIFIED: `make renders` ran successfully 2026-06-27; facets=200 for both PNGs]
Camera flags use --autocenter --viewall so they survive dimension changes without re-tuning.
```

---

## Measurement Worksheet Structure

Grouped for physical efficiency (what you can measure in one standing position / one run around the room):

**Group A — Room envelope** (tape across the full room)
| Param | Description | Measured Value |
|-------|-------------|----------------|
| ROOM_W | Room width, east wall to west wall interior (mm) | |
| ROOM_D | Room depth, north wall to south wall interior (mm) | |
| ROOM_H | Ceiling height above finished floor (mm) | |
| WALL_T | Wall thickness (measure at door jamb reveal or window reveal) | |

**Group B — Door (west wall)**
| Param | Description | Measured Value |
|-------|-------------|----------------|
| DOOR_W | Door clear opening width (mm) | |
| DOOR_H | Door clear opening height (mm) | |
| DOOR_X | Distance from south end of west wall to south (bottom) edge of door opening (mm) | |

**Group C — Window (east wall)**
| Param | Description | Measured Value |
|-------|-------------|----------------|
| WINDOW_W | Window clear opening width (mm) | |
| WINDOW_H | Window clear opening height (mm) | |
| WINDOW_SILL | Window sill height above finished floor (mm) | |
| WINDOW_X | Distance from south end of east wall to south edge of window opening (mm) | |

**Group D — Closet box (SW corner — stand in closet doorway)**
| Param | Description | Measured Value |
|-------|-------------|----------------|
| CLOSET_W | Closet width: east-west extent from west wall inner face (mm) | |
| CLOSET_D | Closet depth: north-south extent from south wall inner face (mm) | |
| CLOSET_H | Closet height (mm) — likely = ROOM_H or slightly less | |
| CLOSET_X | Distance from west wall inner face to west edge of closet box (likely = WALL_T ≈ 0 gap) | |
| CLOSET_Y | Distance from south wall inner face to south edge of closet box (likely = WALL_T ≈ 0 gap) | |

**Group E — Air vent (south wall, floor-level)**
| Param | Description | Measured Value |
|-------|-------------|----------------|
| VENT_W | Vent cover width (mm) | |
| VENT_H | Vent cover height (mm) | |
| VENT_X | Distance from west wall inner face to left edge of vent cover (mm) | |

**Group F — Electrical outlet (south wall) — Note: door no longer on south wall so old guard void removed**
| Param | Description | Measured Value |
|-------|-------------|----------------|
| OUTLET_W | Outlet plate width (mm) — likely standard 70mm, confirm | |
| OUTLET_H | Outlet plate height (mm) — likely standard 100mm, confirm | |
| OUTLET_X | Distance from west wall inner face to left edge of outlet (mm) | |

**Group G — Standing desk (south side, center-ish)**
| Param | Description | Measured Value |
|-------|-------------|----------------|
| DESK_W | Desk frame width (mm) | |
| DESK_D | Desk frame depth (mm) | |
| DESK_H | Desk work-surface height (mm) | |
| DESK_X | Approximate desk left edge x-position from west wall inner face (mm) | |
| DESK_Y | Approximate desk front edge y-position from south wall inner face (mm) | |

**Group H — IKEA Alex units (north wall)**
| Param | Description | Measured Value |
|-------|-------------|----------------|
| ALEX_W | Alex unit width — confirm against IKEA spec (360mm) | |
| ALEX_D | Alex unit depth — confirm against IKEA spec (580mm) | |
| ALEX_H | Alex unit height — confirm against IKEA spec (700mm) | |
| ALEX_X | Approximate west-most Alex unit left edge x from west wall (mm) | |
| ALEX_Y | Approximate Alex units front edge y from south wall (mm) | |
| ALEX_GAP | Gap between the two Alex units (mm) | |

**Group I — Maker / electronics bench (center island)**
| Param | Description | Measured Value |
|-------|-------------|----------------|
| MAKER_W | Maker bench width (mm) | |
| MAKER_D | Maker bench depth (mm) | |
| MAKER_H | Maker bench surface height (mm) | |
| MAKER_X | Approximate bench left edge x from west wall (mm) | |
| MAKER_Y | Approximate bench front edge y from south wall (mm) | |

**Group J — Shelving**
| Param | Description | Measured Value |
|-------|-------------|----------------|
| SHELF_W | Shelving unit width (mm) | |
| SHELF_D | Shelving unit depth (mm) | |
| SHELF_H | Shelving unit height (mm) | |
| SHELF_X | Approximate shelving left edge x from west wall (mm) | |
| SHELF_Y | Approximate shelving front edge y from south wall (mm) | |

**Orientation cross-check (from sketch before measuring):**
- [ ] Door is on the WEST wall (left side when facing the desk)
- [ ] Window is on the EAST wall (right side)
- [ ] Vent is on the SOUTH wall (behind the desk), floor-level
- [ ] Alex units are against the NORTH wall
- [ ] Closet box is in the SOUTHWEST corner

---

## Validation Architecture

> The planner must produce these specific verification gates. Each maps to a phase success criterion.

### Tier 1 — Automated (run after measurement pass, before or after `make renders`)

**Gate 1.1 — Zero ESTIMATED markers (BFOR-01 primary gate):**
```bash
make check-measured
# Passes when: grep -c "// ESTIMATED" params.scad == 0
# Fails when: any // ESTIMATED string remains
```
This requires adding a `check-measured` Makefile target (see Pattern 6). The existing `check-estimated` target must be removed from the `verify` dependency chain.

**Gate 1.2 — Render pipeline succeeds (BFOR-02 primary gate):**
```bash
make renders
# Passes when: both PNGs generated with facets > 0 (F6/Manifold gate)
# Fails when: OpenSCAD geometry error, empty render, or non-manifold geometry
```
The existing `--summary geometry` + `facets > 0` assertion in the Makefile catches degenerate geometry automatically.

**Gate 1.3 — Git diff shows changed renders (visual proof, success criterion #2):**
```bash
git diff --stat renders/
# Expected: renders/floor-plan.png and renders/perspective.png both shown as modified
# Fail signal: no changes = dimensions didn't actually change the model
```

**Gate 1.4 — make verify structural invariants still pass:**
```bash
make verify
# Checks: check-measured (updated), ADR-001 include-not-use, ADR-003 composable shell,
#         Makefile F6 gate, furniture files exist, overview.scad exists, README render embeds
```
Note: `verify` must be updated to call `check-measured` instead of `check-estimated`.

### Tier 2 — Geometry Sanity (run in OpenSCAD GUI or via grep, before committing)

**Gate 2.1 — Door opening on solid wall (no floating void):**
```
Guard: DOOR_X + DOOR_W <= ROOM_D - WALL_T
(Door opening must not extend past the north end of the west wall)
Document as inline comment in params.scad.
```

**Gate 2.2 — Window opening on solid wall:**
```
Guard: WINDOW_X + WINDOW_W <= ROOM_D - WALL_T
(Window must not extend past the north end of the east wall)
```

**Gate 2.3 — Vent not inside closet footprint:**
```
Guard: VENT_X >= CLOSET_X + CLOSET_W  (vent is east of closet)
OR VENT_X + VENT_W <= CLOSET_X        (vent is west of closet — unlikely)
```

**Gate 2.4 — Outlet not inside closet footprint:**
```
Guard: OUTLET_X >= CLOSET_X + CLOSET_W  (outlet is east of closet)
```

**Gate 2.5 — Closet fits within room interior:**
```
Guard: CLOSET_X + CLOSET_W <= ROOM_W - WALL_T
       CLOSET_Y + CLOSET_D <= ROOM_D - WALL_T
```

### Tier 3 — Human Visual Verification (D-12 reconcile against sketch)

**Gate 3.1 — Floor-plan render matches sketch orientation:**
- [ ] Door opening visible on LEFT side (west wall) of floor-plan render
- [ ] Window opening visible on RIGHT side (east wall) of floor-plan render
- [ ] Closet box visible at LOWER-LEFT corner (SW) of floor-plan render
- [ ] Vent mark visible on BOTTOM wall (south wall) of floor-plan render

**Gate 3.2 — Furniture approximate positions match sketch:**
- [ ] Alex units are against the top wall (north) in floor-plan render
- [ ] Desk is near the bottom-center (south, center-ish)
- [ ] Maker bench is in the interior/center area

**Gate 3.3 — Render diff is non-trivial:**
After `make renders`, open the new PNGs and compare to pre-Phase-4 renders committed to the repo. The model should visibly change orientation (door/window moved).

### Verification Pipeline Summary

```
make check-measured        ← zero ESTIMATED markers (Gate 1.1)
make renders               ← geometry valid, PNGs updated (Gate 1.2)
git diff --stat renders/   ← confirms visual change (Gate 1.3)
make verify                ← all structural invariants (Gate 1.4)
[manual inspect floor-plan.png vs sketch] (Gate 3.*)
```

---

## Common Pitfalls

### Pitfall 1: Forgetting to invert the check-estimated gate
**What goes wrong:** After removing all // ESTIMATED markers, `make verify` fails with 35 "missing // ESTIMATED" errors because the old gate asserts their PRESENCE.
**Why it happens:** check-estimated.py was designed for Phase 2-3 to enforce that no measured value ships accidentally. Phase 4 requires the opposite invariant.
**How to avoid:** Phase 4 plan must include updating Makefile to replace `verify: check-estimated` with `verify: check-measured`. This is as important as the params.scad edit.
**Warning signs:** `make verify` failing immediately after measurement pass.

### Pitfall 2: Using the x-axis for door/window position on side walls
**What goes wrong:** Setting DOOR_X for the west wall door as an x-coordinate doesn't make geometric sense — the west wall runs along the y-axis. Translating by [DOOR_X, -1, 0] on a `cube([WALL_T, ROOM_D, ROOM_H])` would place the cutout in the wrong dimension.
**Why it happens:** The existing `wall_south` uses `translate([DOOR_X, -1, 0])` — developers copy this literally to `wall_west` without realizing the axis rotation.
**How to avoid:** For `wall_west()` cutout: `translate([-1, DOOR_X, 0])` (the door position is a y-offset; the -1 is the x-axis overshoot to ensure clean geometry). Similarly for `wall_east()`.
**Warning signs:** Door cutout appears at the bottom or top of the wall in renders rather than as a vertical slice.

### Pitfall 3: Accidentally editing the sync-colors managed block in params.scad
**What goes wrong:** Manually editing anything between `// ── BEGIN GENERATED COLORS` and `// ── END GENERATED COLORS` in params.scad gets silently overwritten next time `make sync-colors` runs.
**Why it happens:** The measurement pass touches params.scad; it's easy to accidentally scroll into the managed region.
**How to avoid:** The measurement worksheet only lists params ABOVE the generated block. Document explicitly in the plan: do NOT touch the COLOR_* region.
**Warning signs:** `make sync-colors` changes the file after the measurement update was committed.

### Pitfall 4: Closet block overlapping wall geometry
**What goes wrong:** The closet `cube([CLOSET_W, CLOSET_D, CLOSET_H])` at `translate([CLOSET_X, CLOSET_Y, WALL_T])` may overlap with the wall slabs if CLOSET_X < WALL_T or CLOSET_Y < WALL_T.
**Why it happens:** The southwest corner walls occupy x=[0, WALL_T] and y=[0, WALL_T]. If the closet block extends into that space, it intersects the wall geometry. OpenSCAD's union semantics mean overlapping geometry in a `color()` block may render oddly (z-fighting in preview; Manifold should be fine for F6).
**How to avoid:** Set CLOSET_X = WALL_T and CLOSET_Y = WALL_T (closet starts at the inner wall face). If measurement reveals a gap, CLOSET_X/CLOSET_Y will be > WALL_T. Either way, document that CLOSET_X must be >= WALL_T.
**Warning signs:** Dark banding or z-fighting artifacts at the wall-closet junction in the preview.

### Pitfall 5: overview.scad furniture positions using old orientation
**What goes wrong:** Furniture positions reference old north-wall orientation. After reorientation, the desk (which should be south-ish) still renders against the north wall if DESK_X/DESK_Y param defaults are not updated.
**Why it happens:** params.scad comments still describe old positions ("desk against north wall, west side"). After D-04 flip, the desk is on the south side.
**How to avoid:** Update params.scad comments for DESK_X/DESK_Y, ALEX_X/ALEX_Y, etc. to reflect the new orientation. Use measurement worksheet approximate positions.
**Warning signs:** Floor-plan render shows desk against the north wall instead of the south wall.

### Pitfall 6: Door swing arc clipping to wrong quadrant
**What goes wrong:** The door swing arc appears in the wrong room quadrant — e.g., sweeping west through the wall instead of east into the room.
**Why it happens:** The arc clip logic (which quadrant to show) depends on the hinge side and swing direction. A west-wall door swings east; the arc must clip to the room-interior side.
**How to avoid:** Door is on west wall (x=WALL_T plane). Arc sweeps in +x direction. The visible quadrant is where x>=0 and y>=0 (relative to the hinge point). Test in GUI preview before committing.
**Warning signs:** Arc appears through the wall in the rendered image.

---

## State of the Art

| Old Approach (Phases 2-3) | Phase 4 Approach | Impact |
|---------------------------|------------------|--------|
| All dims marked `// ESTIMATED` | All dims have measured real values, no `// ESTIMATED` | Model represents reality, not an estimate |
| Door on south wall, window on north wall | Door on west wall, window on east wall | Orientation matches the physical room |
| No closet geometry | SW-corner `closet_block()` module | Room footprint is non-rectangular; floor area loss is modeled |
| No vent geometry | Floor-level `vent_mark()` on south wall | Physical locator survives to STL; furniture can reference vent position |
| `make verify` → `check-estimated` (asserts presence) | `make verify` → `check-measured` (asserts absence) | Gate inverts to match Phase 4 completion state |

---

## Open Questions (RESOLVED)

All four questions are resolved in the Phase 4 plan design (04-01/04-02/04-03). The
resolutions below are reflected in concrete plan tasks; remaining numeric values are
filled by David's one-time measurement (the `autonomous: false` checkpoint in 04-03).

1. **Door hinge side on west wall**
   - What we know: Door is on west wall, just north of closet (D-04). Sketch shows arc.
   - What's unclear: Which jamb is the hinge — north or south of the door opening?
   - Recommendation: Determine from the sketch image (the arc curves toward the hinge side). If unclear, use south-jamb hinge (closest to closet, as suggested by "just north of the closet" language). Can be updated after measurement with no structural change.
   - **RESOLVED:** South-jamb hinge. Plan 04-01 Task 3 places `door_swing_arc()` at the south jamb in `overview.scad`. Re-tunable after measurement with no structural change.

2. **Closet height (CLOSET_H)**
   - What we know: The closet is a box intruding into the room; it has four walls and a ceiling.
   - What's unclear: Is the closet height = ROOM_H (full ceiling) or less? Does it have a shelf/ceiling at a different height?
   - Recommendation: Measure from the closet's ceiling slab to the floor. Default assumption: CLOSET_H ≈ ROOM_H (closet goes to the room ceiling). Can be a separate measured value.
   - **RESOLVED:** CLOSET_H is a measured value (worksheet Group D, 04-02), transcribed in 04-03 Task 2. Default to ROOM_H if the closet runs to the ceiling.

3. **OUTLET_X new position and guard**
   - What we know: OUTLET_X is currently estimated at 2600mm on the south wall. After Phase 4, the old guard ("not in door void") is invalid because the door moved.
   - What's unclear: Where exactly is the outlet in the real room? Is it on the south wall near the desk, or elsewhere?
   - Recommendation: Measure and record. New guard: outlet must not be inside closet x-footprint AND must not be behind vent location. Document inline in params.scad.
   - **RESOLVED:** Measured value (worksheet, 04-02) transcribed in 04-03 Task 2. Re-derived guard `OUTLET_X >= CLOSET_X + CLOSET_W` added in 04-01 Task 1 and sanity-checked in 04-03 Task 2 (D-14).

4. **Are there outlets on other walls?**
   - What we know: Current model has one outlet on south wall. D-04/D-06 confirm vent=south, outlet=somewhere on south wall.
   - What's unclear: Whether there are outlets on north, east, or west walls to model.
   - Recommendation: D-deferred item in CONTEXT.md: "Enumerating every outlet/radiator beyond what's measured as-is now." Measure and add one south-wall outlet for Phase 4; defer additional outlets to Phase 5.
   - **RESOLVED:** Deferred per CONTEXT.md Deferred Ideas / D-14 — Phase 4 models one south-wall outlet; additional outlets are added as encountered, not a Phase 4 completeness gate.

---

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| OpenSCAD (snapshot) | `make renders`, all rendering | ✓ | 2026.06.12 | None needed |
| Python 3 | `check-estimated.py`, `sync-colors.py` | ✓ | 3.14.6 | None needed |
| GNU Make | Build pipeline | ✓ | system (macOS) | Run openscad CLI directly |
| git | Commit render proof | ✓ | 2.50.1 | None needed |
| Tape measure | Physical measurement gate | N/A (human task) | — | None — this is the gate |

**Missing dependencies with no fallback:** None (all tools present).

**Human gate:** The measurement pass itself is a non-automatable human task. A plan checkpoint must be inserted after the worksheet is generated and before params.scad is updated.

---

## Validation Architecture

> See also the full `## Validation Architecture` section above. This section provides the Nyquist sampling view.

### Test Framework
| Property | Value |
|----------|-------|
| Framework | GNU Make targets + Python assert scripts + grep gates (no unit test framework — this is a CAD project) |
| Config file | `Makefile` (root) |
| Quick run command | `make check-measured` |
| Full suite command | `make verify && make renders && git diff --stat renders/` |

### Phase Requirements → Verification Map
| Req ID | Behavior | Test Type | Automated Command | Gate Exists? |
|--------|----------|-----------|-------------------|-------------|
| BFOR-01 | All ESTIMATED markers replaced with real measurements | Make gate | `make check-measured` | Wave 0 — must ADD check-measured target to Makefile |
| BFOR-01 | No ESTIMATED markers remain | grep | `grep -c "// ESTIMATED" params.scad` should return 0 | Implementable immediately |
| BFOR-02 | Model renders as-is with correct orientation | F6 render | `make renders` | Exists (already working) |
| BFOR-02 | Render diff proves model changed | git diff | `git diff --stat renders/` | Manual check after renders |
| BFOR-02 | Closet block present in model | grep | `grep -q "closet_block" models/shell.scad` | Wave 0 — add to verify |
| BFOR-02 | Door on west wall | grep | `grep -q "wall_west.*DOOR\|DOOR.*wall_west" models/shell.scad` | Wave 0 — add to verify |
| BFOR-02 | Vent mark present | grep | `grep -q "vent_mark" models/shell.scad` | Wave 0 — add to verify |

### Sampling Rate
- **Per task commit:** `make verify` (structural invariants only — fast, < 5 seconds)
- **Per wave merge:** `make renders && git diff --stat renders/` (full render + diff check)
- **Phase gate:** All of the above + human visual inspection of floor-plan.png vs sketch

### Wave 0 Gaps
- [ ] `Makefile` — add `check-measured` target, update `verify: check-measured`
- [ ] `Makefile` — add grep gates for `closet_block`, `vent_mark`, door-on-west-wall to `verify` target
- [ ] `docs/measurement-worksheet.md` — pre-generate before human measurement gate

*(If no gaps: "None — existing test infrastructure covers all phase requirements" — NOT the case here; the gate inversion is the primary gap)*

---

## Project Constraints (from CLAUDE.md)

| Directive | Implication for Phase 4 |
|-----------|------------------------|
| `openscad@snapshot` required (not bare `openscad` cask) | Installed and confirmed at 2026.06.12. Do not document bare cask install. |
| BOSL2 + QuackWorks submodules under `models/lib/` | Not used in Phase 4 (shell.scad uses pure cube + difference). `OPENSCADPATH` is already set in Makefile. |
| `params.scad` is leaf-level — never add `include`/`use` inside it | Phase 4 adds new params to params.scad but must NOT add any include/use statements to it. |
| `include <params.scad>` (never `use`) in all consuming files | All furniture and shell files already use `include`. No change needed. |
| `scripts/sync-colors.py` owns the COLOR_* block — do NOT hand-edit | Measurement worksheet must not include or touch COLOR_* params. |
| ADR-003: modular walls, never monolithic polygon | closet_block() is an ADDED module, not a replacement for the wall structure. |
| ADR-004: shell uses base tones only (COLOR_SURFACE/PAPER/INK) | closet_block() and vent_mark() must use base tones. No type-ink colors. |
| Silence is the only failure mode — bias to rapid proof-of-work | Phase 4 should ship the measurement + reorientation in a single sprint, not wait for perfect furniture positions. D-08 approves approximate positions. |
| Cadence: at least weekly pulse-ready proof-of-work | The Phase 4 deliverable itself (reoriented floor-plan.png with real dims) is the pulse artifact. |

---

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Door hinge is at the south jamb of the west wall door opening (door swings north into room) | Pattern 4 (door swing arc) | Arc clips to wrong quadrant in render — cosmetic fix only; no structural impact |
| A2 | CLOSET_H ≈ ROOM_H (closet goes to full ceiling height) | Pattern 5 (new params) | Closet block undershoots or overshoots ceiling — cosmetic; update CLOSET_H from measurement |
| A3 | CLOSET_X = WALL_T (closet sits flush against west wall inner face, no gap) | Pattern 2 (closet_block) | Small gap appears between closet block and wall — update CLOSET_X from measurement |
| A4 | CLOSET_Y = WALL_T (closet sits flush against south wall inner face, no gap) | Pattern 2 (closet_block) | Same as A3 for south wall |
| A5 | VENT_SILL_Z = 0 (vent is truly at floor level, no reveal height) | Pattern 3 (vent_mark) | Vent mark appears floating above floor — update VENT_SILL_Z from measurement |
| A6 | Only one electrical outlet is on the south wall for Phase 4 | Open Questions #4 | Additional outlets not modeled; noted as deferred per CONTEXT.md |

---

## Sources

### Primary (HIGH confidence)
- `params.scad` (inspected 2026-06-27) — 35 ESTIMATED params, no CLOSET_* or VENT_* params, COLOR_* block managed region identified
- `models/shell.scad` (inspected 2026-06-27) — existing outlet_mark() pattern, room() compositor, per-wall modules, OUTLET_SILL_Z/OUTLET_DEPTH as inline constants
- `models/overview.scad` (inspected 2026-06-27) — scene() compositor, furniture placement patterns
- `Makefile` (inspected 2026-06-27) — check-estimated target, verify pipeline, render flags
- `scripts/check-estimated.py` (inspected 2026-06-27) — current gate logic (asserts ALL dims HAVE // ESTIMATED)
- `decisions/ADR-001,002,003,004.md` (inspected 2026-06-27) — locking constraints
- `.planning/phases/04-measurement-refinement-as-is-layout/04-CONTEXT.md` (inspected 2026-06-27) — D-01 through D-14 locked decisions
- `.planning/phases/04-measurement-refinement-as-is-layout/04-room-sketch.jpeg` (viewed 2026-06-27) — confirms NORTH=left orientation; door at bottom (west), window at top (east), closet at bottom-right (SW), vent at right (south), Alex at left (north)
- `[VERIFIED: bash]` — `openscad --version` returns `OpenSCAD version 2026.06.12`; `make renders` produces `F6 OK: facets=200` for both PNGs; `python3 scripts/check-estimated.py` returns `PASSED: 35 dimensions all marked // ESTIMATED`

### Secondary (MEDIUM confidence — inferred from codebase patterns)
- Door swing arc module pattern: standard OpenSCAD `linear_extrude + difference() of two circles + quadrant clip` idiom [ASSUMED — well-known OpenSCAD pattern; not verified via Context7 but structurally simple]

---

## Metadata

**Confidence breakdown:**
- Existing code state: HIGH — all files read directly, all assertions run as shell commands
- New module patterns: HIGH — derived by extending existing verified patterns in the codebase
- Measurement worksheet: HIGH — derived directly from params.scad content
- Door swing arc: MEDIUM — standard OpenSCAD idiom, ASSUMED as well-known

**Research date:** 2026-06-27
**Valid until:** Phase 4 execution (stable; no external dependencies; all findings are from the local codebase)
