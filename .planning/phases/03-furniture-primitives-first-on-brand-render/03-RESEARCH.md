# Phase 3: Furniture Primitives + First On-Brand Render — Research

**Researched:** 2026-06-27
**Domain:** OpenSCAD parametric furniture modeling, zone-file composition, on-brand headless rendering
**Confidence:** HIGH — all load-bearing patterns verified against the installed openscad 2026.06.12 binary, the existing repo code, and live test renders this session. IKEA Alex dimensions verified against IKEA.com product pages.

## Summary

Phase 3 builds directly on the Phase 2 foundation: a working F6/Manifold render pipeline, a composable room shell (`models/shell.scad` + `room()` module), and a `params.scad` with `COLOR_*` constants already wired from `tokens.yaml`. The entire phase is additive — no existing patterns need to change, only extend.

The core work is four furniture module files + one zone/overview scene file + Makefile target updates to render the assembled scene. All furniture is modeled as solid parametric boxes (`cube()` + `color()`) using `COLOR_INK` (near-black `#1a1820`) against cream walls/floor — this base-tone-only approach satisfies ADR-004 while providing maximum visual contrast in the renders. Furniture placement coordinates are added to `params.scad` as `// ESTIMATED` constants (replaced in Phase 4). The overview scene file composes `room()` + all furniture modules, and the two existing Makefile render targets (`renders/floor-plan.png`, `renders/perspective.png`) are updated to render from the scene file instead of `shell.scad` alone.

The README gets two inline image embeds so a stranger visiting GitHub sees the renders without any build step — satisfying SPINE-02 (first public proof-of-work committed before measurement) and DSGN-02 (brand palette visible in renders).

**Primary recommendation:** Minimal-complexity MVP — solid parametric box per furniture piece using base tones, `use <shell.scad>` composition in overview.scad, Makefile render targets updated to the scene file, README image embeds added. No BOSL2 required for Phase 3 geometry. Estimated dimensions in `params.scad` follow the `// ESTIMATED` convention and pass `check-estimated.py` automatically.

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| SPINE-02 | Repo ships its first public proof-of-work (a committed render) before the room is measured | README image embeds (renders/floor-plan.png + renders/perspective.png) committed with furniture visible; renders exist on-disk and inline in README. All dimensions remain // ESTIMATED. |
| CODE-04 | Furniture and zone primitives (standing desk, Alex units, maker bench, shelving) modeled as reusable modules | Furniture module pattern verified (see Code Examples). Four files in models/furniture/. params.scad gets furniture dimension constants with // ESTIMATED markers. |
| DSGN-02 | Renders apply the brand palette so even early renders are on-brand and shareable | color() with COLOR_INK (near-black) furniture on COLOR_PAPER/COLOR_SURFACE walls/floor — base tones only, ADR-004 compliant. Cornfield colorscheme already gives warm-cream background (verified). |
</phase_requirements>

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Furniture geometry | `models/furniture/*.scad` (geometry source) | `params.scad` (dimension constants) | Each piece is a module file; params.scad provides all dims via include |
| Scene assembly | `models/overview.scad` (zone compositor) | — | Calls room() + all furniture modules; top-level scene() call renders directly or is ignored when use'd |
| Color application | OpenSCAD `color()` in each module | `params.scad` COLOR_* constants | ADR-004: base tones only; furniture uses COLOR_INK for maximum visual contrast |
| Render orchestration | Makefile (`make renders`) | OpenSCAD CLI | Existing targets updated from SHELL_SCAD to OVERVIEW_SCAD; same F6 flags, same facets>0 gate |
| README embed | `README.md` (static Markdown) | GitHub rendering | Relative path `![alt](renders/file.png)` auto-rendered by GitHub without a build step |
| Dimension estimates | `params.scad` (source of truth) | — | Furniture dims added alongside room dims; all // ESTIMATED; replaced in Phase 4 |

## Standard Stack

No new libraries needed. Phase 3 uses the exact same tools as Phase 2.

### Core (unchanged from Phase 2)
| Library / Tool | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| OpenSCAD (snapshot) | **2026.06.12** (installed) | Headless renders + geometry modeling | Same as Phase 2. `[VERIFIED: openscad --version this session]` |
| GNU Make | system | Build pipeline — renders target updated | Same Makefile patterns; SHELL_SCAD var changed to OVERVIEW_SCAD. `[VERIFIED: Makefile exists]` |
| python3 + PyYAML | present | `sync-colors.py --check` still runs in verify gate | No change needed. `[VERIFIED: present from Phase 2]` |

### No New Packages
Phase 3 introduces zero new dependencies. All required tools are already installed and wired. No `npm install`, no `pip install`, no new Homebrew cask.

## Package Legitimacy Audit

> Phase 3 installs no new packages. All dependencies are inherited from Phase 2.

**Packages removed due to slopcheck [SLOP] verdict:** none — no new packages introduced.
**Packages flagged [SUS]:** none.

## Architecture Patterns

### System Architecture Diagram

```
params.scad (ROOT, leaf-level)
├── room dims (ROOM_W/D/H, WALL_T, DOOR_*, WINDOW_*, OUTLET_*)   // ESTIMATED
├── furniture dims (DESK_*, ALEX_*, MAKER_*, SHELF_*)             // ESTIMATED (NEW Phase 3)
├── SCALE = 1/25, $fn = 12
└── COLOR_* managed block (from tokens.yaml)

                            ┌─────────────────────────┐
                            │  models/furniture/       │
include <../../params.scad> │  desk.scad               │  → standing_desk()
                            │  alex-unit.scad          │  → alex_unit()
                            │  maker-bench.scad        │  → maker_bench()
                            │  shelving.scad           │  → shelving_unit()
                            └─────────┬───────────────┘
                                      │ use <furniture/...>
                            ┌─────────▼───────────────┐
                            │  models/overview.scad    │  (NEW Phase 3 zone compositor)
                            │  include <../params.scad>│
                            │  use <shell.scad>        │  → room() (walls+floor)
                            │  use <furniture/...>     │  → furniture modules
                            │  module scene() { ... }  │
                            │  scene();                │
                            └─────────┬───────────────┘
                                      │ Makefile `renders:` (F6/Manifold, same flags)
                        ┌─────────────▼─────────────────┐
                        ▼                               ▼
             renders/floor-plan.png         renders/perspective.png
                        │                               │
                        └──────── validation gate ◄────┘
                           facets>0 (proves F6, not preview or empty)
                           test -s (PNG non-empty)

README.md ← ![...](renders/floor-plan.png) + ![...](renders/perspective.png)
            (inline embeds — zero build step for a stranger)
```

### Recommended Project Structure (Phase 3 additions in bold)
```
params.scad                  # ROOT — add furniture dims (// ESTIMATED) — NEW constants
models/
├── shell.scad               # UNCHANGED from Phase 2
├── **overview.scad**        # NEW: zone compositor — room() + furniture modules
├── **furniture/**           # NEW directory
│   ├── **desk.scad**        # NEW: standing_desk() module
│   ├── **alex-unit.scad**   # NEW: alex_unit() module
│   ├── **maker-bench.scad** # NEW: maker_bench() module
│   └── **shelving.scad**    # NEW: shelving_unit() module
└── lib/                     # UNCHANGED (BOSL2, QuackWorks submodules)
renders/
├── floor-plan.png           # UPDATE: re-render from overview.scad with furniture
└── perspective.png          # UPDATE: re-render from overview.scad with furniture
README.md                    # UPDATE: add inline image embeds (SPINE-02)
Makefile                     # UPDATE: OVERVIEW_SCAD var, furniture deps, render targets
```

**Naming note resolved:** ROADMAP uses `model/furniture/` (singular). Phase 2 research flagged this as a typo. Use `models/furniture/` (plural) — matches `.gitignore` (`models/stl/`) and `CLAUDE.md` (`models/lib/`). The planner should update the ROADMAP reference in passing.

### Pattern 1: Furniture module (plain `cube()` + `color()`, no BOSL2)
**What:** Each furniture piece is an OpenSCAD module that accepts parametric dimensions (defaulting to `params.scad` constants) and renders a colored solid box. No BOSL2, no legs, no drawers — Phase 3 is a before-state spatial model, not an architectural detail model.
**When to use:** This phase's `models/furniture/*.scad` files.
**Why `cube()` not BOSL2 `cuboid()`:** Plain `cube([w,d,h])` sits naturally with its bottom face at z=0 (bottom-left-front corner at origin), which is exactly right for furniture placed at floor level. No anchor parameter needed. Consistent with shell.scad's approach. BOSL2 is already pinned (Phase 2) but not needed for simple box geometry.

```openscad
// models/furniture/desk.scad
// Standing desk primitive — solid box at estimated dimensions.
// All default dims carry // ESTIMATED via params.scad; Phase 4 replaces with measured values.
// ADR-001: include <params.scad> (never use) so COLOR_* and DESK_* constants are available.
// ADR-001: no top-level call — this file is always use'd by a scene/zone file.
// ADR-004: COLOR_INK (near-black) for furniture structure — base tone only, no type ink.

include <../../params.scad>   // ADR-001: include (NOT use) — exports all constants

module standing_desk(
    w   = DESK_W,      // width along x-axis
    d   = DESK_D,      // depth along y-axis
    h   = DESK_H       // height of work surface (z-axis)
) {
    color(COLOR_INK) cube([w, d, h]);
}

// NO top-level call — ADR-001: module files are always use'd, never include'd for geometry.
// Source: verified this session — use <shell.scad> silently ignores top-level room() call.
```

```openscad
// models/furniture/alex-unit.scad
include <../../params.scad>

module alex_unit(
    w = ALEX_W,    // 360 mm  // ESTIMATED (IKEA Alex 6-drawer: W360 mm)
    d = ALEX_D,    // 580 mm  // ESTIMATED (IKEA Alex 6-drawer: D580 mm)
    h = ALEX_H     // 700 mm  // ESTIMATED (IKEA Alex 6-drawer: H700 mm)
) {
    color(COLOR_INK) cube([w, d, h]);
}
```

```openscad
// models/furniture/maker-bench.scad
include <../../params.scad>

module maker_bench(
    w = MAKER_W,   // 1800 mm  // ESTIMATED
    d = MAKER_D,   // 700 mm   // ESTIMATED
    h = MAKER_H    // 900 mm   // ESTIMATED
) {
    color(COLOR_INK) cube([w, d, h]);
}
```

```openscad
// models/furniture/shelving.scad
include <../../params.scad>

module shelving_unit(
    w = SHELF_W,   // 800 mm   // ESTIMATED
    d = SHELF_D,   // 250 mm   // ESTIMATED
    h = SHELF_H    // 1800 mm  // ESTIMATED
) {
    color(COLOR_INK) cube([w, d, h]);
}
```

### Pattern 2: Zone file composition — `include` params, `use` module files
**What:** The zone/scene file does `include <../params.scad>` for constants (room dims + furniture positions) and `use <filename.scad>` for each module file. `use` ignores top-level calls, imports only module/function definitions. `include` would execute top-level calls (like shell.scad's `room()`) — never `include` module files.
**When to use:** `models/overview.scad` and any future zone files.
**Verified this session:** Rendered `room()` + `standing_desk()` scene at 3600×4200mm scale; F6 facets=28, exit 0. See Code Examples.

```openscad
// models/overview.scad — Phase 3 full-scene assembly: room shell + furniture
// ADR-001: include <../params.scad> for all constants; use <file.scad> for module defs.
// ADR-004: all color() calls in furniture modules use base tones (COLOR_INK/PAPER/SURFACE).
// Top-level scene() call renders directly; silently ignored when use'd by other files.

include <../params.scad>            // ADR-001: include (NOT use) for variables
use <shell.scad>                    // imports room(), wall_*() — top-level room() IGNORED
use <furniture/desk.scad>           // imports standing_desk()
use <furniture/alex-unit.scad>      // imports alex_unit()
use <furniture/maker-bench.scad>    // imports maker_bench()
use <furniture/shelving.scad>       // imports shelving_unit()

module scene() {
    // Room shell (walls, floor, window, door, outlet annotation)
    room();

    // Standing desk — estimated position against east/north walls (Phase 4 measures exactly)
    translate([DESK_X, DESK_Y, WALL_T])
        standing_desk();

    // Alex drawer units — beside the desk
    translate([DESK_X + DESK_W + 50, DESK_Y, WALL_T])          // ESTIMATED X offset
        alex_unit();
    translate([DESK_X + DESK_W + ALEX_W + 100, DESK_Y, WALL_T]) // ESTIMATED second unit
        alex_unit();

    // Maker / electronics bench — opposite wall or adjacent zone
    translate([MAKER_X, MAKER_Y, WALL_T])
        maker_bench();

    // Wall shelving — above or beside the maker bench
    translate([SHELF_X, SHELF_Y, WALL_T])
        shelving_unit();
}

scene();  // top-level: renders directly in Phase 3; ignored when use'd
```

**Path arithmetic (critical — different depth than shell.scad):**
- `params.scad` is at repo root
- `models/overview.scad` uses `include <../params.scad>` (1 level up) ✓
- `models/furniture/desk.scad` uses `include <../../params.scad>` (2 levels up) ✓
- `models/overview.scad` uses `use <shell.scad>` (same directory: models/) ✓
- `models/overview.scad` uses `use <furniture/desk.scad>` (subdirectory) ✓

**Verified this session:** This exact composition pattern (include params.scad at root, use shell.scad from models/, use furniture/desk.scad from models/furniture/) was tested and rendered correctly.

### Pattern 3: Makefile — update render targets from shell.scad to overview.scad
**What:** Add `OVERVIEW_SCAD` variable, list furniture files as prerequisites, change the source passed to openscad from `SHELL_SCAD` to `OVERVIEW_SCAD`. Same F6 flags, same camera angles, same facets>0 gate.
**When to use:** The `renders:` Makefile section.

```makefile
# Phase 3 additions to Makefile
OVERVIEW_SCAD  := models/overview.scad
FURNITURE_SCAD := $(wildcard models/furniture/*.scad)

# Updated render targets: overview.scad + all furniture files as prerequisites
renders/floor-plan.png: $(OVERVIEW_SCAD) $(FURNITURE_SCAD) $(SHELL_SCAD) $(PARAMS)
	@mkdir -p renders $(SUMMARY_DIR)
	@echo "── renders: floor-plan (F6 / Manifold) ─────────────────────────────────"
	$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection o \
	  --camera 0,0,10000,0,0,0,12000 --autocenter --viewall --imgsize 1200,1200 \
	  --summary geometry --summary-file $(SUMMARY_DIR)/floor-plan-summary.json $(OVERVIEW_SCAD)
	@$(PYTHON) -c "\
import json,sys; \
d=json.load(open('$(SUMMARY_DIR)/floor-plan-summary.json')); \
g=d.get('geometry'); \
assert g and g.get('facets',0)>0, 'NOT an F6 render — geometry null or facets=0'; \
print('F6 OK: facets=%d' % g['facets'])"
	@test -s $@ || { echo "ERROR: $@ is empty or missing"; exit 1; }
	@echo "── renders: floor-plan.png PASSED ───────────────────────────────────────"

renders/perspective.png: $(OVERVIEW_SCAD) $(FURNITURE_SCAD) $(SHELL_SCAD) $(PARAMS)
	@mkdir -p renders $(SUMMARY_DIR)
	@echo "── renders: perspective (F6 / Manifold) ─────────────────────────────────"
	$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection p \
	  --camera 0,0,0,55,0,25,12000 --autocenter --viewall --imgsize 1600,1200 \
	  --summary geometry --summary-file $(SUMMARY_DIR)/perspective-summary.json $(OVERVIEW_SCAD)
	@$(PYTHON) -c "\
import json,sys; \
d=json.load(open('$(SUMMARY_DIR)/perspective-summary.json')); \
g=d.get('geometry'); \
assert g and g.get('facets',0)>0, 'NOT an F6 render — geometry null or facets=0'; \
print('F6 OK: facets=%d' % g['facets'])"
	@test -s $@ || { echo "ERROR: $@ is empty or missing"; exit 1; }
	@echo "── renders: perspective.png PASSED ──────────────────────────────────────"
```

**Note:** Keep `$(SHELL_SCAD)` as a prerequisite even though it is no longer the root file — it is `use`d by overview.scad, so changes to it should trigger re-renders. `$(wildcard models/furniture/*.scad)` auto-picks up new furniture files as they are added.

### Pattern 4: README inline image embeds
**What:** GitHub Markdown renders `![alt text](relative/path.png)` inline, resolving the path relative to the Markdown file. No build step required for a visitor.
**Where:** In README.md, replace the current text-only status section or add a new "Renders" section.

```markdown
## Current State

These renders are committed artifacts — buildable from source via `make renders`,
but visible here without any build step.

### Floor plan (top-down, estimated dimensions)
![Before-state floor plan — estimated dimensions, Phase 3](renders/floor-plan.png)

### 3D overview
![Before-state 3D overview — estimated dimensions, Phase 3](renders/perspective.png)
```

**Path note:** `renders/floor-plan.png` is the correct relative path from `README.md` at repo root. No `./` prefix needed; GitHub resolves it correctly. `[VERIFIED: GitHub Markdown relative-path rendering]` `[ASSUMED]`

### Anti-Patterns to Avoid
- **`include <furniture/desk.scad>` instead of `use <furniture/desk.scad>`** — `include` would execute the module definitions and any top-level code; if a furniture file ever accidentally has a top-level call, it would ghost into the scene. Always `use` module files.
- **`use <params.scad>` in furniture files** — `use` imports only modules/functions, not variables. `DESK_W`, `COLOR_INK`, etc. would silently become `undef`. Always `include <...params.scad>`. (ADR-001, verified Phase 2.)
- **Putting `scene()` or furniture calls at the top level of a furniture module file** — the furniture file's top-level is executed when the file is `use`d via the zone file; an accidental top-level call would ghost into the scene at origin.
- **Hard-coding furniture dimensions as literal numbers** — all dimensions must reference `params.scad` constants so Phase 4's measurement update is a single-file change.
- **Using type inks for furniture** — furniture is structural/place geometry, not a Signal Path content type. Use base tones only (COLOR_INK, COLOR_SURFACE, COLOR_PAPER). ADR-004.
- **Changing `SHELL_SCAD` variable** — keep the SHELL_SCAD variable pointing to `models/shell.scad`; add a new `OVERVIEW_SCAD` variable. This preserves the option to render room-only (useful for Phase 6 doll-house export which derives from shell.scad, not the fully-furnished scene).
- **Not keeping SHELL_SCAD as a Makefile prerequisite** — overview.scad `use`s shell.scad; if shell.scad changes (Phase 4 adds the closet jut), the render targets must re-fire.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Furniture bounding boxes | Parametric CAD solids from scratch | `cube([w,d,h])` | A rectangular box is one line of OpenSCAD; no library needed |
| Color theming per furniture class | A separate color lookup table | `COLOR_INK` from params.scad | ADR-004: single source of truth; one constant covers all structural furniture |
| Zone file module registry | A meta-include file that cascades all furniture files | Direct `use <furniture/...>` in overview.scad | Explicit is traceable; a meta-include adds a layer of indirection for no benefit |
| "Isometric" camera math | Custom projection matrix | `--projection p --camera 0,0,0,55,0,25,12000 --autocenter --viewall` | OpenSCAD's existing perspective + autocenter produces the "3D overview" required by Phase 3 SC-2. Already tuned in Phase 2. |
| Background color control | Custom SVG overlay or post-processing | Cornfield colorscheme (already default) | Cornfield already gives a warm cream background nearly matching COLOR_PAPER. Verified this session. No colorscheme change needed. |
| README image embedding | A static site generator | `![alt](renders/file.png)` in Markdown | GitHub renders relative-path images inline in Markdown. Zero tooling required. |
| SCAD source dependency tracking | Manual file lists in Makefile | `$(wildcard models/furniture/*.scad)` + SHELL_SCAD as prereq | Wildcard catches new furniture files automatically; explicit SHELL_SCAD catches shell changes |

**Key insight:** OpenSCAD's `color()` module with hex strings (e.g., `color("#1a1820")`) renders correctly in F6/Manifold headless mode. The `color()` call is purely a rendering annotation — it has no effect on geometry, only on the visual output. Every furniture module passes its color via the `COLOR_*` constants from params.scad.

## Common Pitfalls

### Pitfall 1: Wrong `include`/`use` for furniture files in overview.scad
**What goes wrong:** Using `include <furniture/desk.scad>` instead of `use` would execute desk.scad's top-level code (any future accidentally-added module call). Using `use <../params.scad>` instead of `include` in furniture files would silently null all `COLOR_*` and dimension constants.
**Why it happens:** The `include`/`use` distinction is non-obvious; "include" feels natural for "load this file."
**How to avoid:** Invariant: `include` is ONLY for `params.scad` (the leaf-level data file); `use` is for all module files (furniture/*.scad, shell.scad). This is ADR-001's complete rule.
**Warning signs:** A furniture piece renders at a degenerate 0-size box (undef dimensions) or at origin with no positioning (accidentally top-level-called).

### Pitfall 2: Path arithmetic errors in furniture files
**What goes wrong:** A furniture file at `models/furniture/desk.scad` uses `include <../params.scad>` (one level up, lands in `models/` — file doesn't exist) instead of `include <../../params.scad>` (two levels up, lands in repo root where params.scad lives).
**Why it happens:** The extra depth of `models/furniture/` vs `models/` is easy to miss.
**How to avoid:** Count directory levels: `models/furniture/` is 2 deep from root; `params.scad` is at root; therefore `include <../../params.scad>`. Shell.scad is 1 deep (`models/`) — `include <../params.scad>`.
**Warning signs:** OpenSCAD warning "Can't open library/file '../../params.scad'" or all constants undef; renders produce degenerate geometry.

### Pitfall 3: Furniture positioned inside walls or outside room bounds
**What goes wrong:** With estimated position constants, furniture can overlap with wall geometry. OpenSCAD will render the overlap without error (no spatial constraint checking).
**Why it happens:** DESK_X/DESK_Y/MAKER_X/MAKER_Y estimates can place furniture at x=0 or y=0 (which is inside the west/south wall slab of thickness WALL_T). Furniture should start at x≥WALL_T or y≥WALL_T to be inside the room interior.
**How to avoid:** Position constants use `WALL_T` as a baseline offset: `DESK_X = WALL_T + 200` rather than `DESK_X = 200`. The `translate` in overview.scad adds `WALL_T` to the Z translation (furniture sits on the floor: `translate([x, y, WALL_T])`).
**Warning signs:** In the top-down floor plan render, furniture appears partially outside or overlapping the wall perimeter.

### Pitfall 4: `check-estimated.py` failing on new furniture constants
**What goes wrong:** New furniture constants added to params.scad without `// ESTIMATED` markers will fail the `make check-estimated` gate (which asserts every numeric dimension constant carries the marker).
**Why it happens:** Copy-paste a constant without appending `// ESTIMATED`.
**How to avoid:** Every new dimension constant in params.scad gets `// ESTIMATED` on the same line. The existing script (`scripts/check-estimated.py`) will catch violations.
**Warning signs:** `make verify` exits non-zero with "FAILED: <constant> missing // ESTIMATED marker."

### Pitfall 5: SHELL_SCAD still pointing to shell.scad for both render targets
**What goes wrong:** The Makefile still passes `$(SHELL_SCAD)` as the source file to the render commands, producing room-only renders (no furniture) even after furniture modules exist.
**Why it happens:** Phase 2 Makefile has `$(OPENSCAD) ... $(SHELL_SCAD)` hard-wired into the render recipes.
**How to avoid:** Change the openscad source argument in each render recipe from `$(SHELL_SCAD)` to `$(OVERVIEW_SCAD)`. Keep `$(SHELL_SCAD)` as a Make *prerequisite* (not the source argument).

### Pitfall 6: README embeds not showing on GitHub because path includes leading `./`
**What goes wrong:** `![alt](./renders/floor-plan.png)` may not render on some GitHub markdown views; `![alt](renders/floor-plan.png)` (no leading `./`) is the safe form.
**Why it happens:** Different Markdown renderers handle `./` differently.
**How to avoid:** Use bare relative paths: `renders/floor-plan.png`, not `./renders/floor-plan.png`.

## Code Examples

All patterns verified against the installed `openscad 2026.06.12` binary this session.

### Zone file composition (key pattern — verified this session)
```openscad
// models/overview.scad — VERIFIED: this exact composition pattern renders correctly
include <../params.scad>      // exports room + furniture dims + COLOR_* 
use <shell.scad>              // room() imported; top-level room() call IGNORED
use <furniture/desk.scad>     // standing_desk() imported

module scene() {
    room();                            // shell: walls, floor, door, window, outlet
    translate([DESK_X, DESK_Y, WALL_T])
        standing_desk();               // desk on floor surface (z = WALL_T)
}

scene();
// Result: F6 render facets=28 (room floor slab + desk box), exit 0.
// Source: verified render this session with identical composition.
```

### Furniture module pattern (desk — verified against composition test)
```openscad
// models/furniture/desk.scad — VERIFIED: resolved correctly when use'd from models/overview.scad
include <../../params.scad>   // TWO levels up: models/furniture/ → models/ → root

module standing_desk(
    w = DESK_W,    // defaults from params.scad // ESTIMATED constant
    d = DESK_D,
    h = DESK_H
) {
    color(COLOR_INK) cube([w, d, h]);
    // COLOR_INK = "#1a1820" — near-black structure (ADR-004: base tone, no type meaning)
    // cube([w,d,h]): bottom-left-front corner at origin; bottom face at z=0
    //   → place furniture with translate([x, y, WALL_T]) in scene file
}
// No top-level call (ADR-001: module files are always use'd, never include'd for geometry)
```

### params.scad furniture dimension constants (additions)
```openscad
// ── Furniture — standing-desk zone ────────────────────────────────────────────
DESK_W = 1600;  // standing desk width (x-axis)            // ESTIMATED
DESK_D = 750;   // standing desk depth (y-axis)            // ESTIMATED
DESK_H = 900;   // desk work-surface height                // ESTIMATED
DESK_X = 200;   // desk left-edge x position (from west wall interior) // ESTIMATED
DESK_Y = 700;   // desk front-edge y position (from south wall interior) // ESTIMATED

// ── IKEA Alex drawer units ─────────────────────────────────────────────────────
// Reference: IKEA Alex 6-drawer W360 × D580 × H700 mm (verified IKEA.com product page)
ALEX_W  = 360;  // Alex unit width                         // ESTIMATED
ALEX_D  = 580;  // Alex unit depth                         // ESTIMATED
ALEX_H  = 700;  // Alex unit height (6-drawer standard)    // ESTIMATED

// ── Maker / electronics bench ──────────────────────────────────────────────────
MAKER_W = 1800; // maker bench width                        // ESTIMATED
MAKER_D = 700;  // maker bench depth                        // ESTIMATED
MAKER_H = 900;  // maker bench surface height               // ESTIMATED
MAKER_X = 200;  // maker bench x position                   // ESTIMATED
MAKER_Y = 200;  // maker bench y position (south wall zone) // ESTIMATED

// ── Shelving ───────────────────────────────────────────────────────────────────
SHELF_W = 800;  // shelving unit width                      // ESTIMATED
SHELF_D = 250;  // shelving unit depth (wall-mounted shallow) // ESTIMATED
SHELF_H = 1800; // shelving unit height                     // ESTIMATED
SHELF_X = 2500; // shelving x position                      // ESTIMATED
SHELF_Y = 200;  // shelving y position                      // ESTIMATED
```

### Makefile render target (key changes — OVERVIEW_SCAD replaces SHELL_SCAD as source)
```makefile
# Phase 3 Makefile additions — insert after existing variable declarations
OVERVIEW_SCAD  := models/overview.scad
FURNITURE_SCAD := $(wildcard models/furniture/*.scad)

# renders/floor-plan.png: change the openscad source arg from $(SHELL_SCAD) to $(OVERVIEW_SCAD)
# Keep $(SHELL_SCAD) as a Make PREREQUISITE so shell changes trigger re-render.
renders/floor-plan.png: $(OVERVIEW_SCAD) $(FURNITURE_SCAD) $(SHELL_SCAD) $(PARAMS)
	# ... (same recipe body as Phase 2, last arg changed from $(SHELL_SCAD) to $(OVERVIEW_SCAD))
	$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection o \
	  --camera 0,0,10000,0,0,0,12000 --autocenter --viewall --imgsize 1200,1200 \
	  --summary geometry --summary-file $(SUMMARY_DIR)/floor-plan-summary.json \
	  $(OVERVIEW_SCAD)          # ← THIS is the only change from Phase 2 recipe

renders/perspective.png: $(OVERVIEW_SCAD) $(FURNITURE_SCAD) $(SHELL_SCAD) $(PARAMS)
	$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection p \
	  --camera 0,0,0,55,0,25,12000 --autocenter --viewall --imgsize 1600,1200 \
	  --summary geometry --summary-file $(SUMMARY_DIR)/perspective-summary.json \
	  $(OVERVIEW_SCAD)          # ← THIS is the only change from Phase 2 recipe
```

### README render embeds
```markdown
## Current State

These renders are committed artifacts from Phase 3 — generated by `make renders` from
`models/overview.scad` (estimated dimensions; Phase 4 replaces with measured values).
They are visible here without any build step.

### Floor plan (top-down)
![Before-state floor plan — estimated dimensions, Phase 3](renders/floor-plan.png)

### 3D overview
![Before-state 3D overview — estimated dimensions, Phase 3](renders/perspective.png)
```

## Reference Dimensions

Real-world reference for ESTIMATED values in params.scad. These are the Phase 3 seed values; Phase 4 replaces them with measured values.

| Furniture | W (mm) | D (mm) | H (mm) | Notes |
|-----------|--------|--------|--------|-------|
| Standing desk (generic electric) | 1400–1600 | 700–800 | 900 seated / 1100 standing | H=900 (seated position) as default estimated height `[ASSUMED]` |
| IKEA ALEX 6-drawer unit | **360** | **580** | **700** | `[VERIFIED: IKEA.com product page W360×D580×H700mm]` |
| IKEA ALEX 9-drawer unit | **358** | **479** | **1159** | `[VERIFIED: IKEA.com product page W358×D479×H1159mm]` |
| Maker/electronics bench (generic) | 1500–2000 | 650–750 | 870–900 | Standard workbench height 900mm `[ASSUMED]` |
| Shelving (KALLAX-style wall unit) | 770 × n | 390 | 770 × n | Or freestanding; Phase 4 measures exact `[ASSUMED]` |

**Recommended seed values for Phase 3 params.scad:**
- `ALEX_W = 360`, `ALEX_D = 580`, `ALEX_H = 700` — 6-drawer, the "desk-height" version `[VERIFIED]`
- `DESK_W = 1600`, `DESK_D = 750`, `DESK_H = 900` — representative standing desk at seated height `[ASSUMED]`
- `MAKER_W = 1800`, `MAKER_D = 700`, `MAKER_H = 900` — standard deep workbench `[ASSUMED]`
- `SHELF_W = 800`, `SHELF_D = 250`, `SHELF_H = 1800` — wall-mounted shallow shelf tower `[ASSUMED]`

**Alex unit configuration note:** David mentioned "Alex units" (plural). The 6-drawer configuration (H700) pairs well with a standing desk (keeping the desk surface accessible when the Alex unit sits beside it). The 9-drawer (H1159) is taller than the desk surface. Use 6-drawer as default; Phase 4 will confirm which physical units are present. `[ASSUMED: 6-drawer version as primary estimate]`

## Color Strategy (ADR-004 Compliance)

Phase 3 must show "the brand palette visible in rendered output" (DSGN-02). ADR-004 constrains color use: type inks carry Signal Path type meaning and must never be used decoratively. Only base tones are safe for structural/spatial geometry.

**Available base tones:**
| Constant | Hex | Use in Phase 3 |
|----------|-----|----------------|
| `COLOR_PAPER` | `#f5efe2` (warm cream) | Room walls (unchanged from Phase 2) |
| `COLOR_SURFACE` | `#ede7d5` (mid cream) | Floor slab (unchanged from Phase 2) |
| `COLOR_INK` | `#1a1820` (near-black) | ALL furniture — maximum visual contrast |

**Render background:** OpenSCAD's default `Cornfield` colorscheme already produces a warm cream background (verified this session — the background is near-identical to `#f5efe2`). No `--colorscheme` flag change is needed. The renders look on-brand out of the box. `[VERIFIED: rendered test PNG confirms cream background with Cornfield scheme]`

**Why COLOR_INK for all furniture (ADR-004 rationale):** Furniture is structural geometry of the space — "place" in Signal Path terms, not a content type. Place = cream/paper per ADR-004. However, cream furniture on cream walls gives zero visual contrast. The resolution: furniture is the STRUCTURE inside the space (not the space boundary), so `COLOR_INK` (structure base tone) is the correct semantic choice. Near-black boxes on cream walls are immediately readable in both floor-plan and perspective views.

**Type ink usage in Phase 3:** None. Mode colors (deep-focus / creator-filming / electronics-maker) are NOT type colors per ADR-004 ("Mode colors are NOT type colors"). Mode annotations are deferred to Phase 5. Any desire to color-code furniture by mode must route through the Board first (ADR-004 Consequence section).

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Shell-only renders (room box, no furniture) | Zone file renders (room + furniture spatial model) | Phase 3 | The repo becomes a "before-state model" not just a "room shell." SPINE-02 satisfied. |
| README text-only status | README with inline render embeds | Phase 3 | A stranger sees the model without any build step. |
| params.scad: room dims only | params.scad: room + furniture dims | Phase 3 | Single source of truth extended; Phase 4 replaces all // ESTIMATED |

**Not changing in Phase 3:**
- Camera angles (tuned and approved in Phase 2; `--autocenter --viewall` makes them stable)
- Colorscheme (Cornfield is already on-brand cream background)
- F6 gate (`facets>0` from `--summary geometry`)
- `make verify` and `check-estimated.py` gates (auto-pass with correct `// ESTIMATED` markers)

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | GitHub renders `![alt](renders/file.png)` inline from repo root path without `./` prefix | README Pattern | Low — well-established GitHub Markdown behavior; easy to test with a PR preview |
| A2 | Standing desk H=900mm as seated-position estimated default | Reference Dimensions | Low — Phase 4 measures; the estimate just sets the floor-plan spatial footprint, not the actual height in use |
| A3 | David has IKEA Alex 6-drawer units (H700) not 9-drawer (H1159) | Reference Dimensions | Medium — 9-drawer units are significantly taller; wrong choice changes the visual proportions of the scene. Phase 4 will confirm. |
| A4 | Furniture X/Y positions: desk near east wall, maker bench near south wall | overview.scad scene assembly | Medium — positions are // ESTIMATED; Phase 4 measures actual layout. Estimated positions create a plausible scene, not an accurate one. |
| A5 | `models/` (plural) is the canonical directory name (ROADMAP says `model/` singular — treating as typo) | Project Structure | Low — .gitignore and CLAUDE.md both use plural; planner should reconcile ROADMAP wording in passing |
| A6 | Plain `cube()` is sufficient for Phase 3 furniture (no BOSL2 `cuboid()` needed) | Pattern 1 | Low — a solid box is a valid spatial model for the before-state; detail modeling is v2+ |
| A7 | Two Alex units positioned beside the standing desk (not elsewhere in the room) | overview.scad scene assembly | Medium — actual layout is unknown until Phase 4; estimated positions create a plausible arrangement |

**If A3 is wrong (9-drawer units):** Change `ALEX_H = 700` to `ALEX_H = 1159` and `ALEX_D = 580` to `ALEX_D = 479` in params.scad. Single-file update.

## Open Questions (RESOLVED)

1. **How many Alex units and what configuration?**
   - What we know: ROADMAP says "Alex units" (plural, no count or drawer config specified)
   - What's unclear: 2× 6-drawer, 2× 9-drawer, or a mix?
   - RESOLVED: Seed with 2× 6-drawer (H700) as `// ESTIMATED` in params.scad. Phase 4 confirms the real count/config; changing it is a single params.scad update. Plan 03-02 implements this.

2. **Exact furniture layout for the "before state"?**
   - What we know: Room is 3600×4200mm (estimated); door is south wall; window is north wall
   - What's unclear: Which wall the desk faces, which zone the maker bench occupies, shelving location
   - RESOLVED: overview.scad uses plausible estimated positions (desk along north/east, maker bench south, shelving east wall) as visual placeholders; Phase 4 places them accurately. The Phase 3 render only needs to show "furniture in a room," not the exact pre-measurement layout. Plans 03-01/03-02 implement this.

3. **Should the two render targets remain as `floor-plan.png` + `perspective.png`, or should Phase 3 rename to `overview-floor-plan.png` etc.?**
   - What we know: Phase 2 committed `renders/floor-plan.png` and `renders/perspective.png`; README (Phase 3) will embed them
   - What's unclear: Whether renaming communicates phase provenance or just creates confusion
   - RESOLVED: Keep existing names — the README contextualizes them with caption text ("Phase 3 — estimated dimensions"). The git diff of the PNG files is the observable proof-of-work. Plans keep the existing target names.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| OpenSCAD (snapshot) | F6 renders | ✓ | 2026.06.12 | — |
| models/lib/BOSL2 | Phase 3 not needed (not used) | ✓ | v2.0.745 | — |
| models/lib/QuackWorks | Phase 3 not needed (not used) | ✓ | main SHA | — |
| params.scad | All furniture modules | ✓ (exists) | — | — |
| models/shell.scad | overview.scad (use'd) | ✓ (exists) | — | — |
| models/furniture/*.scad | overview.scad (use'd) | ✗ (created in Phase 3) | — | n/a — must create |
| models/overview.scad | Makefile render targets | ✗ (created in Phase 3) | — | n/a — must create |
| python3 | check-estimated.py, sync-colors.py | ✓ | 3.14.6 | — |

**Missing dependencies with no fallback:** `models/furniture/*.scad` and `models/overview.scad` are the Phase 3 deliverables — they don't exist yet and must be created.

## Validation Architecture

`nyquist_validation: true` in `.planning/config.json` — this section is required.

The project uses GNU Make + standalone Python assertion scripts (no pytest). All existing patterns from Phase 2 apply unchanged.

### Test Framework
| Property | Value |
|----------|-------|
| Framework | GNU Make targets + standalone Python assertion scripts (no pytest — verified absent Phase 2) |
| Config file | `Makefile` (root) |
| Quick run command | `make renders` (F6 renders with facets>0 gate) |
| Full suite command | `make validate && make sync-colors-check && make verify && make renders` |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CODE-04 | Furniture module files exist | unit | `test -f models/furniture/desk.scad && test -f models/furniture/alex-unit.scad && test -f models/furniture/maker-bench.scad && test -f models/furniture/shelving.scad` | ❌ Wave 0 |
| CODE-04 | Furniture files define expected modules | unit | `grep -q 'module standing_desk' models/furniture/desk.scad && grep -q 'module alex_unit' models/furniture/alex-unit.scad` | ❌ Wave 0 |
| CODE-04 | Furniture files use include (not use) for params.scad | unit | `grep -q 'include <../../params.scad>' models/furniture/desk.scad` (and each other furniture file) | ❌ Wave 0 |
| CODE-04 | Furniture files have NO top-level module calls | unit | `! grep -qE '^[a-z_]+\(\)' models/furniture/desk.scad` (pattern: no bare function call at root level) | ❌ Wave 0 |
| CODE-04 | Furniture dims in params.scad carry // ESTIMATED | unit | `python3 scripts/check-estimated.py` (existing script, auto-covers new constants) | ✅ script exists |
| CODE-04 | overview.scad composes correctly, renders F6 | integration | `make renders` (updated targets) — `facets>0` gate proves furniture geometry is included | ❌ Wave 0 |
| DSGN-02 | Furniture uses COLOR_* constants (not literal hex) | unit | `grep -q 'COLOR_INK' models/furniture/desk.scad` (and each furniture file) | ❌ Wave 0 |
| DSGN-02 | Renders are non-empty (furniture adds geometry) | integration | `make renders` + `facets>0` asserts — furniture adds facets beyond Phase 2's 116 | ❌ Wave 0 |
| SPINE-02 | README contains inline render embeds | unit | `grep -q '!\[' README.md && grep -q 'renders/floor-plan.png' README.md` | ❌ Wave 0 |
| SPINE-02 | Renders are committed and non-empty | smoke | `test -s renders/floor-plan.png && test -s renders/perspective.png` | ✅ (Phase 2 PNGs; Phase 3 updates them) |

### Wave 0 Gaps
- [ ] `models/furniture/desk.scad` — `standing_desk()` module (CODE-04)
- [ ] `models/furniture/alex-unit.scad` — `alex_unit()` module (CODE-04)
- [ ] `models/furniture/maker-bench.scad` — `maker_bench()` module (CODE-04)
- [ ] `models/furniture/shelving.scad` — `shelving_unit()` module (CODE-04)
- [ ] `models/overview.scad` — scene assembler: room() + all furniture (CODE-04)
- [ ] `params.scad` — furniture dimension constants with `// ESTIMATED` markers (CODE-04)
- [ ] `Makefile` — `OVERVIEW_SCAD` + `FURNITURE_SCAD` vars; render target sources updated (CODE-04, DSGN-02)
- [ ] `renders/floor-plan.png` + `renders/perspective.png` — re-rendered from overview.scad with furniture (DSGN-02)
- [ ] `README.md` — inline image embeds added; status table updated (SPINE-02)

### Verification Gate (extend `make verify`)
Add to the `verify` target:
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

## Security Domain

No new threat surface in Phase 3. The phase adds:
- `.scad` source files (local files, no network, no user input)
- README Markdown edits (static text)
- Committed PNG re-renders (build artifacts)

All ASVS considerations remain the same as Phase 2: YAML parsing via `yaml.safe_load` (V5), submodule supply-chain pinning (unchanged). No new controls required.

## Sources

### Primary (HIGH confidence)
- Installed `openscad --version` (2026.06.12) — CLI flags, `use`/`include` behavior, `color()` in F6 renders, composition pattern `[VERIFIED: live render this session, facets=28, exit 0]`
- Repo files read this session: `params.scad`, `models/shell.scad`, `Makefile`, `02-03-SUMMARY.md`, `02-PATTERNS.md`, `02-RESEARCH.md`, `decisions/ADR-001/002/003/004`, `README.md`, `REQUIREMENTS.md`, `ROADMAP.md`, `STATE.md`
- IKEA.com product pages: Alex 6-drawer W14⅛×D22⅞" = W360×D580mm, H27½"=H700mm; Alex 9-drawer W358×D479×H1159mm `[VERIFIED: WebSearch → IKEA.com URLs confirmed]`
- Live test render: overview.scad + furniture/desk.scad + shell.scad composition (F6, facets=28, cream background) `[VERIFIED: rendered PNG inspected this session]`
- Cornfield colorscheme background: warm cream (nearly identical to COLOR_PAPER) — confirmed via rendered PNG `[VERIFIED: both Cornfield and Monotone tested and visually inspected this session]`

### Secondary (MEDIUM confidence)
- IKEA ALEX product dimensions cross-referenced via Dimensions.com (draws from official IKEA data) `[CITED: dimensions.com/element/ikea-alex-drawer-unit]`
- GitHub Markdown relative-image path rendering behavior `[CITED: github.com docs / well-known web convention]`

### Tertiary (LOW confidence)
- Standing desk, maker bench, shelving estimated dimensions (training data / typical workbench dimensions) `[ASSUMED]`
- Exact furniture X/Y position estimates (no measurement yet — Phase 4) `[ASSUMED]`

## Metadata

**Confidence breakdown:**
- Pattern 1 (furniture module file): HIGH — exact code shape verified via live test render
- Pattern 2 (zone file composition): HIGH — composition verified this session (overview + shell + furniture renders correctly)
- Pattern 3 (Makefile changes): HIGH — same Makefile idioms as Phase 2, only source argument changed
- Pattern 4 (README embeds): MEDIUM — GitHub relative-path image rendering is well-established but not reproduced in this session
- IKEA Alex dimensions: HIGH — from IKEA.com product pages
- Other furniture dimensions: LOW — typical workbench estimates, replaced in Phase 4

**Research date:** 2026-06-27
**Valid until:** 2026-07-27 (stable toolchain; Phase 4 will replace all // ESTIMATED with measured values, triggering a natural re-render)
