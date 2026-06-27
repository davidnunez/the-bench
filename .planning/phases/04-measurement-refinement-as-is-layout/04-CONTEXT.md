# Phase 4: Measurement Refinement + As-Is Layout - Context

**Gathered:** 2026-06-27
**Status:** Ready for planning

<domain>
## Phase Boundary

Measure the physical office exactly once, then refine the model to match reality:
replace every `// ESTIMATED` marker in `params.scad` with a real measured value, and
re-model the room **as-is** so walls, openings, the protruding closet, the air vent,
electrical outlets, and current furniture match the actual room. `make renders`
regenerates all PNGs; the git diff on render files is the visual proof.

Scope anchor (BFOR-01, BFOR-02). The standalone-furniture *print/export* mechanics and
the three-mode annotations are **out of scope** (Phase 6 and Phase 5 respectively).
</domain>

<decisions>
## Implementation Decisions

### Closet geometry (protruding box, not alcove)
- **D-01:** The closet is a **solid rectangular volume that protrudes into the room** at
  the southwest corner — a boxed-in closet occupying interior floor area. It is NOT an
  alcove cut out of a wall.
- **D-02:** Model it via **wall-segment / block modules** (chosen: "model jut via wall
  segments"), consistent with ADR-003's per-wall-module rule. Add a dedicated interior
  block module (e.g. `closet_block()`) plus `CLOSET_W / CLOSET_D / CLOSET_H / CLOSET_X /
  CLOSET_Y` params. **Never** collapse the footprint into a single monolithic polygon
  (ADR-003 anti-pattern).
- **D-03:** ADR-003 amendment note: an L-shaped / protruding footprint is represented by
  an **added interior block module**, not by abandoning the modular-walls approach. The
  closet's two room-facing faces are the interior surfaces of interest.

### As-is orientation correction (beyond dimension refinement)
- **D-04:** The room sketch (`04-room-sketch.jpeg`) shows the real orientation differs
  from the current estimated model. Measurement is **not just a resize** — opening
  host-walls must be reassigned:
  - **Door** → **west** wall (with swing arc), just north of the closet. *(Current model: south wall.)*
  - **Window** → **east** wall. *(Current model: north wall.)*
  - **Air vent** → **south** wall, floor-level, near the desk.
  - **Alex units** → **north** wall.
  - **Desk** → **south** side, center-ish.
- **D-05:** The Phase-4 update must reorient `shell.scad` wall modules and the
  door/window cutouts to these host walls, then apply measured dimensions — both, in one
  pass.

### Vents + outlets = physical locators on the dollhouse
- **D-06:** The air vent (south wall, floor-level) **and** the electrical outlets are
  modeled as **low-relief physical marks on the shell**, extending the existing
  `outlet_mark()` pattern. Intent: they must **survive STL export and be visible on the
  printed dollhouse shell**, so that while physically arranging furniture pieces inside
  the printed shell, David can see where vents/outlets are.
- **D-07:** Add `VENT_*` params for the vent locator (reuse the outlet relief depth
  convention). These are accurate-location features — the vent/outlet **positions matter**
  (unlike furniture positions).

### Furniture: accurately SIZED + modular, positions approximate
- **D-08:** Furniture in the model does **not** need precise positions — approximate
  placement (nearest ~50mm) is fine. Priority is **correct sizing** from measurement:
  the furniture `*_W / *_D / *_H` markers get real measured values.
- **D-09:** Each furniture item stays a **standalone modular module** so it can later be
  printed as a separate, correctly-scaled piece that David places by hand inside the
  printed shell. The export/print mechanics are **Phase 6** — Phase 4 only guarantees
  correct dimensions + modularity.
- **D-10:** This **relaxes ROADMAP success criterion #3** ("furniture positions match")
  to: furniture **positions approximate**, furniture **sizes accurate**, and **vent +
  outlet locations accurate**. The verifier should NOT fail the phase on imprecise
  furniture placement.

### Measurement workflow
- **D-11:** Generate a **grouped measurement worksheet/checklist** covering every
  `// ESTIMATED` marker (room footprint, walls, door, window, vent, closet box, furniture
  sizes) for David to fill in **once**.
- **D-12:** **Reconcile against the sketch/photos** (chosen option 1): cross-check
  positions/orientation and flag anything that looks off before finalizing.
- **D-13:** A **single update pass** replaces every `// ESTIMATED` with the measured
  value. Verification gate: `grep -c "// ESTIMATED" params.scad` must return **0** (no
  estimated dimension remains). Replacing the marker (optionally `// MEASURED 2026-06-27`)
  is acceptable; a bare value is also acceptable as long as no `// ESTIMATED` survives.

### Guards
- **D-14:** Because orientation changes and furniture positions are approximate, prefer
  **measured literal positions** over the current against-wall derived formulas where it
  simplifies the reorientation. Preserve the *principle* of the existing guards (an
  opening/outlet/vent must sit on solid wall, never float in a void), but re-derive them
  for the new wall assignments. Keep it simple.

### Claude's Discretion
- Exact module/param naming, worksheet file format and location.
- Whether to keep any derived formulas vs. literal values (lean literal given D-08/D-14).
- Render camera tuning for the reoriented room; `$fn` stays per ADR-001 (Makefile override).
- Closet color tone (base tones only per ADR-004).
</decisions>

<specifics>
## Specific Ideas

- "Not so much an alcove but more like a rectangle that extends into the room" — the
  closet is a corner box intruding on floor space (see `04-room-sketch.jpeg`).
- "As I'm moving furniture physically around the model, I will know where the vents and
  outlets are" — vents/outlets are reference locators on the physical print.
- "Model doesn't really need to precisely position all furniture — though it should
  provide separate printable models, correctly sized (and ideally matching structure)
  that I can place inside the shell."
- "The furniture should be modular, generally."
</specifics>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase scope & requirements
- `.planning/ROADMAP.md` — Phase 4 section: goal + success criteria (note #3 relaxed by D-10).
- `.planning/REQUIREMENTS.md` — BFOR-01 (single measurement refinement), BFOR-02 (model as-is).

### As-is room input
- `.planning/phases/04-measurement-refinement-as-is-layout/04-room-sketch.jpeg` — David's
  hand sketch: closet (SW corner, protruding), door (west), window (east), vent (south),
  Alex (north), desk (south-center). Source of truth for orientation.

### Model files to change
- `params.scad` — 36 `// ESTIMATED` markers to replace; add CLOSET_* and VENT_* params.
- `models/shell.scad` — wall modules + `outlet_mark()` pattern to extend (closet_block, vent mark); reorient door/window host walls.

### Governing ADRs
- `decisions/ADR-001-openscad-include-vs-use.md` — params.scad is leaf-level; `include` not `use`; UPPER_SNAKE naming; `$fn` via Makefile.
- `decisions/ADR-002-dollhouse-print-scale.md` — SCALE locked (1:25); not estimated.
- `decisions/ADR-003-modular-dollhouse-walls.md` — modular per-wall modules; closet must follow this (D-02/D-03), never a monolithic polygon.
- `decisions/ADR-004-semantic-color-integrity.md` — shell uses base tones only, no type inks.
</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `outlet_mark()` in `models/shell.scad` — low-relief render-only module (OUTLET_DEPTH=5mm
  protrusion). Direct pattern to extend for the vent locator and additional outlets (D-06/D-07).
- `wall_north/south/east/west()` modules — per-wall difference() cubes; the place to
  reassign door/window cutouts and add the closet block (D-05).
- `room()` compositor in `shell.scad` — assembles floor + walls + outlet; closet + vent
  marks get added here.
- Furniture modules already exist as standalone files: `models/furniture/{desk,alex-unit,maker-bench,shelving}.scad` — already modular (supports D-09).

### Established Patterns
- Every real-world dimension carries a trailing `// ESTIMATED` marker (params.scad header
  documents the Phase-4 contract). Measurement pass removes/replaces them.
- Position guards documented inline (e.g., OUTLET_X must stay outside the door void).

### Integration Points
- `make renders` regenerates committed PNGs — git diff on renders is the visual proof (success criterion #2).
- `scripts/sync-colors.py` owns the COLOR_* block in params.scad — do NOT hand-edit it.
</code_context>

<deferred>
## Deferred Ideas

- **Standalone furniture STL export + physical print mechanics** — Phase 6 (DOLL-01/DOLL-02). Phase 4 only ensures furniture is correctly sized + modular.
- **Three-mode (deep-focus / creator-filming / electronics-maker) zone annotations** — Phase 5 (BFOR-03).
- **Equipment/inventory YAML manifest** — Phase 5 (BFOR-04).
- **Enumerating every outlet/radiator beyond what's measured as-is now** — add as encountered; not a Phase-4 completeness gate.
</deferred>

---

*Phase: 04-measurement-refinement-as-is-layout*
*Context gathered: 2026-06-27*
