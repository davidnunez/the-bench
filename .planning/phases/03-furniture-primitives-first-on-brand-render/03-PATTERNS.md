# Phase 3: Furniture Primitives + First On-Brand Render — Pattern Map

**Mapped:** 2026-06-27
**Files analyzed:** 8 (4 new furniture modules + 1 new scene assembler + 3 modifications)
**Analogs found:** 8 / 8

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `models/furniture/desk.scad` | geometry-module | transform | `models/shell.scad` — `floor_base()` / `wall_*()` modules | exact |
| `models/furniture/alex-unit.scad` | geometry-module | transform | `models/shell.scad` — `floor_base()` / `wall_east()` | exact |
| `models/furniture/maker-bench.scad` | geometry-module | transform | `models/shell.scad` — `floor_base()` / `wall_*()` | exact |
| `models/furniture/shelving.scad` | geometry-module | transform | `models/shell.scad` — `floor_base()` / `wall_*()` | exact |
| `models/overview.scad` | scene-compositor | transform | `models/shell.scad` — `room()` compositor module | role-match |
| `params.scad` | config | N/A | `params.scad` (itself — extend existing blocks) | exact |
| `Makefile` | build | N/A | `Makefile` (itself — extend existing render targets) | exact |
| `README.md` | docs | N/A | `README.md` (itself — extend Status section) | exact |

---

## Pattern Assignments

### `models/furniture/desk.scad` (geometry-module, transform)

**Analog:** `models/shell.scad`

**Header comment pattern** (shell.scad lines 1–15):
```openscad
// ─────────────────────────────────────────────────────────────────────────────
// models/furniture/desk.scad — standing desk primitive (solid box, estimated dims)
//
// Architecture: ADR-001 — include <../../params.scad> (never use — `use` makes
// all constants silently undef). No top-level call — always use'd by scene files.
//
// Colors: ADR-004 — COLOR_INK (near-black) for structural furniture geometry.
// No BOSL2: plain cube([w,d,h]) is sufficient for Phase 3 before-state model.
// All default dims carry // ESTIMATED via params.scad; Phase 4 replaces with measured.
// ─────────────────────────────────────────────────────────────────────────────
```

**Include pattern** (shell.scad line 17):
```openscad
include <../../params.scad>   // ADR-001: include (NOT use) — exports all constants
                              // TWO levels up: models/furniture/ → models/ → repo root
```

**Module with parameter defaults pattern** (shell.scad lines 22–26, 58–60):
```openscad
// Analog: floor_base() and wall_east() — simple cube() with no parameters:
module floor_base() {
    cube([ROOM_W, ROOM_D, WALL_T]);
}

module wall_east(connector_female = true) {
    cube([WALL_T, ROOM_D, ROOM_H]);
}

// NEW pattern (parameterized defaults from params.scad constants):
module standing_desk(
    w = DESK_W,
    d = DESK_D,
    h = DESK_H
) {
    color(COLOR_INK) cube([w, d, h]);
}
```

**Color pattern** (shell.scad lines 88, 100–101):
```openscad
// Analog: outlet_mark colored with COLOR_INK at call site
color(COLOR_INK)
    translate([OUTLET_X, WALL_T, OUTLET_SILL_Z])
        outlet_mark();

// In furniture modules, color() wraps the cube() INSIDE the module:
color(COLOR_INK) cube([w, d, h]);
```

**No top-level call convention** (shell.scad line 106 — note this comment):
```openscad
// Top-level call: renders directly in Phase 2; silently ignored when `use`d in Phase 3.
room();
// Furniture files: NO top-level call at all — they are always use'd, never the root file.
```

**Apply this pattern to:** `alex-unit.scad`, `maker-bench.scad`, `shelving.scad` — identical structure, only module name and `params.scad` constant names differ.

---

### `models/furniture/alex-unit.scad` (geometry-module, transform)

**Analog:** `models/shell.scad` — same pattern as desk.scad above.

**Key difference from desk.scad:** `include <../../params.scad>`, module name `alex_unit`, defaults `ALEX_W / ALEX_D / ALEX_H`.

```openscad
include <../../params.scad>

module alex_unit(
    w = ALEX_W,
    d = ALEX_D,
    h = ALEX_H
) {
    color(COLOR_INK) cube([w, d, h]);
}
// No top-level call.
```

---

### `models/furniture/maker-bench.scad` (geometry-module, transform)

**Analog:** `models/shell.scad` — same pattern. Module name `maker_bench`, defaults `MAKER_W / MAKER_D / MAKER_H`.

```openscad
include <../../params.scad>

module maker_bench(
    w = MAKER_W,
    d = MAKER_D,
    h = MAKER_H
) {
    color(COLOR_INK) cube([w, d, h]);
}
// No top-level call.
```

---

### `models/furniture/shelving.scad` (geometry-module, transform)

**Analog:** `models/shell.scad` — same pattern. Module name `shelving_unit`, defaults `SHELF_W / SHELF_D / SHELF_H`.

```openscad
include <../../params.scad>

module shelving_unit(
    w = SHELF_W,
    d = SHELF_D,
    h = SHELF_H
) {
    color(COLOR_INK) cube([w, d, h]);
}
// No top-level call.
```

---

### `models/overview.scad` (scene-compositor, transform)

**Analog:** `models/shell.scad` — specifically the `room()` compositor module (lines 86–106) which assembles sub-modules with color and translate.

**Header comment pattern** (shell.scad lines 1–15):
```openscad
// ─────────────────────────────────────────────────────────────────────────────
// models/overview.scad — Phase 3 full-scene assembly: room shell + furniture
//
// Architecture: ADR-001 — include <../params.scad> for constants;
// use <filename.scad> for all module files (never include module files).
// ADR-004 — all color() calls in furniture modules use base tones only.
// Top-level scene() call renders directly; silently ignored when use'd.
// ─────────────────────────────────────────────────────────────────────────────
```

**Include/use pattern** (shell.scad line 17 is the include reference; use pattern is the Phase 3 extension):
```openscad
include <../params.scad>             // ADR-001: include (NOT use) — exports all constants
                                     // ONE level up: models/ → repo root
use <shell.scad>                     // imports room() — top-level room() call IGNORED
use <furniture/desk.scad>            // imports standing_desk()
use <furniture/alex-unit.scad>       // imports alex_unit()
use <furniture/maker-bench.scad>     // imports maker_bench()
use <furniture/shelving.scad>        // imports shelving_unit()
```

**Compositor module with translate pattern** (shell.scad lines 86–106):
```openscad
// Analog: room() composes sub-modules with color() and translate()
module room() {
    color(COLOR_SURFACE) floor_base();
    color(COLOR_PAPER) {
        wall_south();
        translate([0, ROOM_D - WALL_T, 0]) wall_north();
        wall_west();
        translate([ROOM_W - WALL_T, 0, 0]) wall_east();
    }
    color(COLOR_INK)
        translate([OUTLET_X, WALL_T, OUTLET_SILL_Z])
            outlet_mark();
}

// NEW compositor pattern for overview.scad:
module scene() {
    room();    // shell: walls, floor, door, window, outlet

    translate([DESK_X, DESK_Y, WALL_T])
        standing_desk();

    translate([DESK_X + DESK_W + 50, DESK_Y, WALL_T])
        alex_unit();                                          // ESTIMATED X offset
    translate([DESK_X + DESK_W + ALEX_W + 100, DESK_Y, WALL_T])
        alex_unit();                                          // ESTIMATED second unit

    translate([MAKER_X, MAKER_Y, WALL_T])
        maker_bench();

    translate([SHELF_X, SHELF_Y, WALL_T])
        shelving_unit();
}

scene();   // top-level: renders directly; silently ignored when use'd
```

**Z-floor placement convention** (shell.scad line 101 — OUTLET_SILL_Z for annotation; furniture uses WALL_T):
```openscad
// Outlet mark at OUTLET_SILL_Z above floor:
translate([OUTLET_X, WALL_T, OUTLET_SILL_Z]) outlet_mark();

// Furniture sits on top of the floor slab (floor slab is WALL_T thick):
translate([DESK_X, DESK_Y, WALL_T]) standing_desk();
//                           ^^^^^^ furniture bottom face at z=WALL_T (top of floor slab)
```

---

### `params.scad` (config — extend existing)

**Analog:** `params.scad` itself — copy the block structure and `// ESTIMATED` marker convention.

**Block header pattern** (params.scad lines 18–21):
```openscad
// ── Room footprint (millimetres, real-world dimensions) ───────────────────────
ROOM_W = 3600;  // room width  (east–west axis)          // ESTIMATED
ROOM_D = 4200;  // room depth  (north–south axis)         // ESTIMATED
ROOM_H = 2400;  // ceiling height above finished floor    // ESTIMATED
```

**Section separator + constant format** (params.scad lines 24–26):
```openscad
// ── Walls ─────────────────────────────────────────────────────────────────────
WALL_T = 150;   // wall thickness                         // ESTIMATED
```

**Multi-constant section with inline comments** (params.scad lines 28–38):
```openscad
// ── Door opening (south wall) ────────────────────────────────────────────────
DOOR_W = 900;   // door clear opening width               // ESTIMATED
DOOR_H = 2100;  // door clear opening height              // ESTIMATED
DOOR_X = 400;   // door left edge x-position on south wall // ESTIMATED
```

**New furniture block to add** — insert after existing dimension blocks, before `// ── Print scale` line (params.scad line 51):
```openscad
// ── Furniture — standing-desk zone ────────────────────────────────────────────
DESK_W = 1600;  // standing desk width (x-axis)                    // ESTIMATED
DESK_D = 750;   // standing desk depth (y-axis)                    // ESTIMATED
DESK_H = 900;   // desk work-surface height                        // ESTIMATED
DESK_X = 200;   // desk left-edge x position (from west wall interior) // ESTIMATED
DESK_Y = 700;   // desk front-edge y position (from south wall interior) // ESTIMATED

// ── IKEA Alex drawer units ─────────────────────────────────────────────────────
// Reference: IKEA Alex 6-drawer W360 × D580 × H700 mm (IKEA.com product page)
ALEX_W  = 360;  // Alex unit width                                // ESTIMATED
ALEX_D  = 580;  // Alex unit depth                                // ESTIMATED
ALEX_H  = 700;  // Alex unit height (6-drawer standard)           // ESTIMATED

// ── Maker / electronics bench ──────────────────────────────────────────────────
MAKER_W = 1800; // maker bench width                               // ESTIMATED
MAKER_D = 700;  // maker bench depth                               // ESTIMATED
MAKER_H = 900;  // maker bench surface height                      // ESTIMATED
MAKER_X = 200;  // maker bench x position                          // ESTIMATED
MAKER_Y = 200;  // maker bench y position (south wall zone)        // ESTIMATED

// ── Shelving ───────────────────────────────────────────────────────────────────
SHELF_W = 800;  // shelving unit width                             // ESTIMATED
SHELF_D = 250;  // shelving unit depth (wall-mounted shallow)      // ESTIMATED
SHELF_H = 1800; // shelving unit height                            // ESTIMATED
SHELF_X = 2500; // shelving x position                             // ESTIMATED
SHELF_Y = 200;  // shelving y position                             // ESTIMATED
```

**Critical: `// ESTIMATED` is mandatory on every new constant** — `scripts/check-estimated.py` enforces this in `make verify`. Copy the trailing alignment with spaces to match the existing column style.

---

### `Makefile` (build — extend existing render targets)

**Analog:** `Makefile` itself — extend the Phase 2 render target pattern.

**Variable declaration pattern** (Makefile lines 28–29):
```makefile
SHELL_SCAD  := models/shell.scad
PARAMS      := params.scad
```

**New variable block to add** after existing Phase 2 vars (after line 29):
```makefile
OVERVIEW_SCAD  := models/overview.scad
FURNITURE_SCAD := $(wildcard models/furniture/*.scad)
```

**Render target prerequisite pattern** (Makefile lines 71, 89):
```makefile
# Existing Phase 2 pattern:
renders/floor-plan.png: $(SHELL_SCAD) $(PARAMS)
renders/perspective.png: $(SHELL_SCAD) $(PARAMS)

# Phase 3 pattern — add OVERVIEW_SCAD + FURNITURE_SCAD; keep SHELL_SCAD as prereq:
renders/floor-plan.png: $(OVERVIEW_SCAD) $(FURNITURE_SCAD) $(SHELL_SCAD) $(PARAMS)
renders/perspective.png: $(OVERVIEW_SCAD) $(FURNITURE_SCAD) $(SHELL_SCAD) $(PARAMS)
```

**Render recipe body pattern** (Makefile lines 73–84) — the ONLY change is the last argument:
```makefile
# Existing (Phase 2) — last arg is $(SHELL_SCAD):
$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection o \
  --camera 0,0,10000,0,0,0,12000 --autocenter --viewall --imgsize 1200,1200 \
  --summary geometry --summary-file $(SUMMARY_DIR)/floor-plan-summary.json $(SHELL_SCAD)

# Phase 3 — last arg becomes $(OVERVIEW_SCAD); everything else unchanged:
$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection o \
  --camera 0,0,10000,0,0,0,12000 --autocenter --viewall --imgsize 1200,1200 \
  --summary geometry --summary-file $(SUMMARY_DIR)/floor-plan-summary.json $(OVERVIEW_SCAD)
```

**F6 gate pattern** (Makefile lines 77–83) — copy verbatim, only summary file path changes per target:
```makefile
@$(PYTHON) -c "\
import json,sys; \
d=json.load(open('$(SUMMARY_DIR)/floor-plan-summary.json')); \
g=d.get('geometry'); \
assert g and g.get('facets',0)>0, 'NOT an F6 render — geometry null or facets=0'; \
print('F6 OK: facets=%d' % g['facets'])"
@test -s $@ || { echo "ERROR: $@ is empty or missing"; exit 1; }
```

**verify target extension pattern** (Makefile lines 128–138) — add new `@test -f` and `@grep -q` assertions after existing gates:
```makefile
@echo "── verify: furniture module files exist ─────────────────────────────────"
@test -f models/furniture/desk.scad
@test -f models/furniture/alex-unit.scad
@test -f models/furniture/maker-bench.scad
@test -f models/furniture/shelving.scad
@echo "── verify: overview.scad exists ─────────────────────────────────────────"
@test -f models/overview.scad
@echo "── verify: README has render embeds ─────────────────────────────────────"
@grep -q 'renders/floor-plan.png' README.md
@grep -q 'renders/perspective.png' README.md
```

**PHONY declaration** (Makefile line 37) — no change needed (targets are file targets, not PHONY).

---

### `README.md` (docs — extend Status section)

**Analog:** `README.md` itself — extend the existing Status table and add a new "Current State" section.

**Status table pattern** (README.md lines 109–118):
```markdown
| Phase | What ships | Status |
|-------|-----------|--------|
| 1 — Public Spine + Design System + ADRs | README, brand tokens, label SVG, four load-bearing ADRs | Complete |
| 2 — Parametric Foundation | OpenSCAD installed, `params.scad`, BOSL2 + QuackWorks submodules, room shell, first committed render | In progress |
| 3 — Furniture Primitives + First Render | Furniture modules, before-state model, on-brand committed render | Not started |
```

**Phase 3 Status table update** — change Phase 2 to Complete, Phase 3 to In progress or Complete:
```markdown
| 2 — Parametric Foundation | OpenSCAD installed, `params.scad`, BOSL2 + QuackWorks submodules, room shell, first committed render | Complete |
| 3 — Furniture Primitives + First Render | Furniture modules, before-state model, on-brand committed render | Complete |
```

**Inline image embed pattern** — add a "Current State" section before or after Status. GitHub renders `![alt](path)` with bare relative path (no `./`):
```markdown
## Current State

These renders are committed artifacts from Phase 3 — generated by `make renders` from
`models/overview.scad` (estimated dimensions; Phase 4 replaces with measured values).
Visible here without any build step.

### Floor plan (top-down)
![Before-state floor plan — estimated dimensions, Phase 3](renders/floor-plan.png)

### 3D overview
![Before-state 3D overview — estimated dimensions, Phase 3](renders/perspective.png)
```

**Repo tree pattern** (README.md lines 60–86) — add new furniture entries:
```markdown
├── models/
│   ├── shell.scad                      # Room shell — four walls, floor, estimated dims from params.scad
│   ├── overview.scad                   # Phase 3 scene assembler — room() + all furniture modules
│   ├── furniture/
│   │   ├── desk.scad                   # standing_desk() — solid box primitive, estimated dims
│   │   ├── alex-unit.scad              # alex_unit() — IKEA Alex 6-drawer, estimated dims
│   │   ├── maker-bench.scad            # maker_bench() — electronics workbench, estimated dims
│   │   └── shelving.scad               # shelving_unit() — wall shelving, estimated dims
│   └── lib/
```

---

## Shared Patterns

### ADR-001: include vs use rule
**Source:** `models/shell.scad` line 17; `params.scad` lines 4–5
**Apply to:** All new `.scad` files

The invariant is binary and absolute:
- `include <...params.scad>` — used ONLY for `params.scad` (the leaf data file). Exports all variables (COLOR_*, dimension constants).
- `use <...filename.scad>` — used for ALL module files (shell.scad, furniture/*.scad). Imports only module/function definitions; ignores top-level calls and variables.

```openscad
// In furniture files (models/furniture/ — 2 levels from root):
include <../../params.scad>   // correct — exports DESK_W, COLOR_INK, etc.

// In overview.scad (models/ — 1 level from root):
include <../params.scad>      // correct
use <shell.scad>              // correct — imports room(), ignores top-level room()
use <furniture/desk.scad>     // correct — imports standing_desk()
```

Violation symptoms: `use <params.scad>` silently nulls all constants → degenerate 0-size geometry. `include <furniture/desk.scad>` executes any accidental top-level call → ghost geometry at origin.

### ADR-004: Color assignment for structural geometry
**Source:** `models/shell.scad` lines 88–101; `params.scad` lines 66–68
**Apply to:** All furniture module files

```openscad
// Base tone constants available in params.scad:
COLOR_PAPER   = "#f5efe2";   // walls (used in shell.scad)
COLOR_SURFACE = "#ede7d5";   // floor slab (used in shell.scad)
COLOR_INK     = "#1a1820";   // structural elements — ALL Phase 3 furniture

// Pattern in shell.scad:
color(COLOR_SURFACE) floor_base();          // floor
color(COLOR_PAPER) { wall_south(); ... }    // walls
color(COLOR_INK) translate([...]) outlet_mark();  // structure annotation

// Pattern in furniture modules:
color(COLOR_INK) cube([w, d, h]);   // all furniture — maximum contrast on cream walls
```

Type ink constants (`COLOR_SIGNAL`, `COLOR_PROBE`, `COLOR_BROADCAST`, etc.) must NOT be used in furniture or shell geometry — ADR-004 strictly reserves them for Signal Path typed content.

### // ESTIMATED marker convention
**Source:** `params.scad` lines 19–49 (all dimension constants)
**Apply to:** All new numeric constants added to `params.scad`

```openscad
ROOM_W = 3600;  // room width  (east–west axis)          // ESTIMATED
```

Every numeric dimension constant gets `// ESTIMATED` as a trailing inline comment, aligned with existing column spacing. `scripts/check-estimated.py` asserts this in `make verify` — any constant without the marker causes a non-zero exit. No exceptions.

### No top-level calls in module files
**Source:** `models/shell.scad` line 106 (the single exception: `room();` is at top-level because shell.scad can render standalone in Phase 2)
**Apply to:** All `models/furniture/*.scad` files

Furniture files have NO top-level call — they are always `use`d by a scene file, never the root file passed to OpenSCAD. Shell.scad's `room();` is the boundary case (intentional, documented). Furniture files must not replicate it.

### Makefile recipe structure
**Source:** `Makefile` lines 62–102
**Apply to:** Phase 3 Makefile modifications

All render recipes share three structural invariants (do not change these):
1. `@mkdir -p renders $(SUMMARY_DIR)` — directory guard first
2. `$(RENDER_FLAGS)` — always `--render --backend Manifold --hardwarnings -D '$$fn=64'`
3. F6 facets>0 gate via `--summary geometry` + Python assertion + `test -s $@`

---

## No Analog Found

No files in this phase lack an analog. All eight files have direct codebase precedents.

---

## Metadata

**Analog search scope:** repo root, `models/`, `scripts/`, `Makefile`, `README.md`, `params.scad`
**Files scanned:** 6 source files read in full (params.scad, models/shell.scad, Makefile, README.md, 03-RESEARCH.md)
**Pattern extraction date:** 2026-06-27
