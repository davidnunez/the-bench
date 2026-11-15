# Roadmap: The Bench — v1 "Before + Spine"

## Overview

The Bench is a living, version-controlled model of a physical home office/studio — "space as code" — built in public as a Signal Path Probe. The v1 "Before + Spine" milestone inverts the v0 failure mode (stalled at 4% behind a measurement gate): the public spine and first render ship before any tape measure is picked up; measurement is a single non-blocking refinement step in Phase 4; and every phase ends with a pulse-ready proof-of-work artifact committed to the repo. The arc: public presence with brand and ADRs → parametric room shell on estimated dims → first on-brand committed render → real measurement refines the model → three modes annotated + manifest validated → physical doll-house printed and photographed as the v1 capstone.

## Phases

**Phase Numbering:**

- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [x] **Phase 1: Public Spine + Design System + ADRs** - Live public repo with thesis, brand tokens, label template SVG, and load-bearing ADRs — zero dependency on OpenSCAD or measuring the room (completed 2026-06-27)
- [x] **Phase 2: Parametric Foundation — Toolchain + Room Shell + Pipeline** - OpenSCAD installed and pinned, `params.scad` with estimated dims, room shell renderable, Makefile pipeline produces committed PNGs (completed 2026-06-27)
- [x] **Phase 3: Furniture Primitives + First On-Brand Render** - Furniture and zone modules complete the before-state model; first on-brand committed render ships before measurement (completed 2026-06-27)
- [ ] **Phase 4: Measurement Refinement + As-Is Layout** - Room measured exactly once; estimated params replaced with real dims; model renders the actual before-state
- [ ] **Phase 5: Three Modes + Equipment Manifest** - Three modes annotated in model per zone; equipment manifest validated as structured data
- [ ] **Phase 6: Doll-House Export + Physical Print** - Room model exported to STL; doll-house 3D-printed and photographed as the v1 capstone pulse — the prelude artifact that hands off to the v2 physical redesign, not the project's end
- [ ] **Phase 6.1: Declutter Triage — inventory, sort, dispatch** (INSERTED) - The office is inventoried and pared to only what stays; everything else is dispatched or parked as a named follow-up. Runs Sun 2026-11-15, before the 🎨 style and 📐 layout passes

## North Star — Next Milestone (v2, not yet scoped)

**v2 "Alive" — Physical Bench Redesign** is the main event: real changes to the physical office — layout, cable management with the printed organizers, lighting, AV/streaming, the workbench. v1 "Before + Spine" produces the model and the doll-house that *spec, de-risk, and narrate* that redesign; Phase 6's printed doll-house is the **prelude artifact that hands off to v2**, not the project's end. Scope for v2 is deliberately deferred — it will be shaped from what the v1 probe surfaces (this is a Probe; meandering is the point).

## Phase Details

### Phase 1: Public Spine + Design System + ADRs

**Goal**: The probe is live on GitHub with a complete spine (thesis, brand, identity, LICENSE), design tokens, a label template SVG, and load-bearing ADRs — with zero dependency on physical measurement or OpenSCAD
**Mode:** mvp
**Depends on**: Nothing (first phase)
**Requirements**: SPINE-01, SPINE-03, SPINE-04, CODE-06, DSGN-01, DSGN-03
**Success Criteria** (what must be TRUE):

  1. A stranger landing on the GitHub repo immediately understands the before→alive thesis, the environment-as-provenance philosophy, the over-engineering-as-hook angle, and can follow a back-link to the governing Board Signal
  2. The repo carries an open LICENSE and public-facing metadata appropriate for a build-in-public project
  3. `design-system/tokens.yaml` encodes the full refreshed palette (cream `#f5efe2` / near-black `#1a1820` / terracotta `#ec6a43` / plum `#4a2a57` / magenta `#c63c82`) and type scale (Archivo / Newsreader / IBM Plex Mono)
  4. A printable label template SVG is committed, generated from the design tokens, demonstrating the design-system-to-physical pipeline before any `.scad` file is written
  5. `decisions/ADR-001` (include-vs-use with `$fn` convention) and `decisions/ADR-002` (doll-house print scale 1:25 vs 1:50) are committed, locking load-bearing OpenSCAD choices before a single `.scad` file is written

**Plans**: 4 plans (Wave 1: 01-01, 01-02, 01-03 parallel · Wave 2: 01-04)
Plans:
**Wave 1**

- [x] 01-01-PLAN.md — Public README spine + MIT LICENSE (SPINE-01, SPINE-04)
- [x] 01-02-PLAN.md — Design-system token→label pipeline: tokens.yaml + generator + first SVG (DSGN-01, DSGN-03)
- [x] 01-03-PLAN.md — Four load-bearing ADRs (include/use+$fn, 1:25 scale, modular walls, color integrity) (CODE-06)

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 01-04-PLAN.md — Publish public repo + metadata + Phase-1 pulse log (SPINE-01, SPINE-03, SPINE-04)

**UI hint**: yes

### Phase 2: Parametric Foundation — Toolchain + Room Shell + Pipeline

**Goal**: OpenSCAD is installed and pinned to the snapshot cask, `params.scad` holds estimated room dimensions as the single source of truth, the room shell is renderable, and the Makefile pipeline produces committed PNGs via the F6/Manifold backend
**Mode:** mvp
**Depends on**: Phase 1
**Requirements**: CODE-01, CODE-02, CODE-03, CODE-05
**Success Criteria** (what must be TRUE):

  1. The setup command (`brew install --cask openscad@snapshot`) is documented and reproduces the exact pinned toolchain in one step; BOSL2 and QuackWorks submodules are pinned and resolvable via `OPENSCADPATH`
  2. `params.scad` is present at root with all dimensions explicitly marked `// ESTIMATED` and all `COLOR_*` constants wired from tokens.yaml; every other `.scad` file begins with `include <params.scad>` (never `use`)
  3. Running `make renders` produces valid top-plan and perspective PNGs of the room shell and commits them without any manual OpenSCAD GUI step
  4. The Makefile enforces F6 (Manifold) as the only render backend for committed artifacts — F5 preview is never used for output committed to the repo

**Plans**: 3 plans (Wave 1: 02-01, 02-02 parallel · Wave 2: 02-03)
Plans:

**Wave 1**

- [x] 02-01-PLAN.md — params.scad single source of truth: estimated dims + SCALE + tokens-derived COLOR_* + check gates (CODE-02)
- [x] 02-02-PLAN.md — Pin BOSL2 + QuackWorks submodules under models/lib + one-command reproducible setup docs (CODE-01)

**Wave 2** *(blocked on 02-01)*

- [x] 02-03-PLAN.md — Composable room shell + Makefile F6/Manifold render pipeline → first committed PNGs (CODE-03, CODE-05)

### Phase 3: Furniture Primitives + First On-Brand Render

**Goal**: As a builder working in public, I want to ship the Bench's before-state rendered on-brand inline in the README, so that a stranger who finds the repo wants to follow along.
**Mode:** mvp
**Depends on**: Phase 2
**Requirements**: SPINE-02, CODE-04, DSGN-02
**Success Criteria** (what must be TRUE):

  1. The standing desk, Alex units, maker bench, and shelving are modeled as reusable parametric modules in `models/furniture/` and compose correctly into zone files
  2. Zone files assemble shell + furniture; at least two zone view PNGs are committed (top-down floor plan + isometric overview)
  3. All committed renders use `COLOR_*` constants from `params.scad` — the brand palette is visible in rendered output without any manual color override
  4. A stranger visiting the GitHub repo sees committed renders inline in README without taking any rendering step — the repo is visually alive before the room is measured

**Plans**: 3 plans (Wave 1: 03-01 · Wave 2: 03-02 · Wave 3: 03-03 checkpoint)
Plans:
**Wave 1**

- [x] 03-01-PLAN.md — First on-brand render in README: standing-desk slice end-to-end (params + desk.scad + overview.scad + Makefile + README embeds) (SPINE-02, CODE-04, DSGN-02)

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 03-02-PLAN.md — Complete the before-state furniture set: Alex units + maker bench + shelving modules composed and re-rendered (CODE-04, DSGN-02)

**Wave 3** *(blocked on Wave 2 completion)*

- [x] 03-03-PLAN.md — Human-verify: on-brand visual quality + inline GitHub display (DSGN-02, SPINE-02)

### Phase 4: Measurement Refinement + As-Is Layout

**Goal**: The room is physically measured exactly once; all `// ESTIMATED` markers in `params.scad` are replaced with real dimensions; the model renders the actual before-state with accurate geometry and furniture positions
**Mode:** mvp
**Depends on**: Phase 3
**Requirements**: BFOR-01, BFOR-02
**Success Criteria** (what must be TRUE):

  1. Every `// ESTIMATED` marker in `params.scad` has been replaced with a real measured value — no estimated dimension remains in the file
  2. Running `make renders` after measurement regenerates all PNGs; the git diff on render files is the observable visual proof that real measurements changed the model
  3. The room is modeled as-is: walls, door swing, window placement, and current furniture positions match the actual measured room

**Plans**: 3 plans (Wave 1: 04-01, 04-02 parallel · Wave 2: 04-03 — measurement gate)
Plans:
**Wave 1**

- [x] 04-01-PLAN.md — As-is structural reorientation: door→west, window→east, SW closet_block, south vent_mark, furniture repositioned (BFOR-02)
- [x] 04-02-PLAN.md — Validation infra: inverted check-measured gate + grouped measurement worksheet (BFOR-01)

**Wave 2** *(blocked on Wave 1 + David's physical measurement)*

- [ ] 04-03-PLAN.md — Measure once, transcribe to params.scad (0 ESTIMATED), flip Makefile gate, regenerate render diff (BFOR-01, BFOR-02)

### Phase 5: Three Modes + Equipment Manifest

**Goal**: The three modes (deep-focus, creator-filming, electronics-maker) are annotated in the model per zone, and the equipment manifest captures all current items as validated, zone-tagged, mode-tagged structured data
**Mode:** mvp
**Depends on**: Phase 4
**Requirements**: BFOR-03, BFOR-04
**Success Criteria** (what must be TRUE):

  1. Each zone in the model carries a mode annotation — a human reading the `.scad` files can identify which mode(s) each zone serves without consulting external documentation
  2. Zone-specific renders (focus-desk, creator-filming, maker-bench) are committed as PNGs that make the mode differences between zones visible
  3. `inventory/manifest.yaml` lists all current equipment with zone and mode tags and passes `make validate` (yamllint + check-jsonschema) with zero errors

**Plans**: TBD

### Phase 6: Doll-House Export + Physical Print

**Goal**: The room model is exported to a printable STL via the OpenSCAD-native path, deriving directly from `params.scad`; the doll-house is 3D-printed at the scale locked in ADR-002; the physical object is photographed and committed as the v1 milestone capstone pulse — the prelude/capstone artifact that hands off to the v2 physical redesign ("Alive"), not the project's end
**Mode:** mvp
**Depends on**: Phase 5
**Requirements**: DOLL-01, DOLL-02
**Success Criteria** (what must be TRUE):

  1. `floor-plan.scad` derives the doll-house STL directly from `params.scad` via `linear_extrude` + `difference()` — one source of truth shared with the parametric room model, not a separate file
  2. The committed STL passes a non-manifold check in a slicer before printing — F6 (Manifold) is the enforced export path; F5 is never used for any committed STL
  3. The physical doll-house is 3D-printed at the scale locked in ADR-002, photographed with authentic WIP photography (no AI imagery), and the photo is committed under `pulses/001-doll-house/`
  4. A `v1` git tag is applied after the print photo commits — the milestone boundary is traceable in the repo history

**Plans**: TBD

### Phase 6.1: Declutter Triage — inventory, sort, dispatch (INSERTED)

**Goal**: The office holds only what is staying. Everything in the room has been seen once, put in exactly one of six buckets, and either dispatched (trash out, recycling and donations bagged, other-room items delivered) or parked as a named follow-up project. The kept items are captured as a coarse inventory that feeds the style and layout passes and seeds the Phase 5 manifest.
**Mode:** mvp
**Depends on**: Nothing. Inserted 2026-11-14: it is step 1 of the W46 ONE Thing (declutter → style pass → layout pass), so it runs ahead of Phases 4-03/5/6. The decimal number keeps it out of the way of Phases 7–8 (v1.1 Style & Aesthetics, on branch `worktree-style-milestone`), which it precedes in time.
**Requirements**: DCL-01, DCL-02, DCL-03 (phase-local, defined in 06.1-CONTEXT.md)
**Scope guard**: Triage and first dispatch only. Where kept things go, how they are stored, and what to buy are the style and layout passes, not this phase.
**Success Criteria** (what must be TRUE):

  1. `inventory/office-keep.yaml` lists every kept item or group, by zone, with a category and, where useful, a photo reference. It is coarse: groups, not screws.
  2. `inventory/follow-ups.md` lists every PARK item as a project with a first physical action (e.g. "greenclover: power on, update, list what's worth keeping").
  3. Trash is out of the house; donate is bagged and in the car or by the door; recycling and e-waste are boxed for drop-off; other-room items are delivered. Nothing sits in the room waiting on a decision.
  4. Before and after photos of each zone are committed under `pulses/002-declutter/` as the phase's pulse.

**Plans**: 1 plan (Wave 1: 06.1-01 live run with David, a checkpoint)
Plans:
**Wave 1**

- [ ] 06.1-01-PLAN.md — Live triage run: stage → inventory sweep → sort → dispatch → capture (DCL-01, DCL-02, DCL-03). Run sheet: `06.1-RUN-SHEET.md`

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4 → 5 → 6 (6.1 is inserted and runs first, on 2026-11-15)

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Public Spine + Design System + ADRs | 4/4 | Complete   | 2026-06-27 |
| 2. Parametric Foundation — Toolchain + Room Shell + Pipeline | 3/3 | Complete   | 2026-06-27 |
| 3. Furniture Primitives + First On-Brand Render | 3/3 | Complete   | 2026-06-27 |
| 4. Measurement Refinement + As-Is Layout | 2/3 | In Progress|  |
| 5. Three Modes + Equipment Manifest | 0/TBD | Not started | - |
| 6. Doll-House Export + Physical Print | 0/TBD | Not started | - |
| 6.1. Declutter Triage — inventory, sort, dispatch (INSERTED) | 0/1 | Planned | - |
