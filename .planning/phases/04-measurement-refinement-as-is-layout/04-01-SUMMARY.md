---
phase: 04-measurement-refinement-as-is-layout
plan: 01
subsystem: openscad-model
tags: [openscad, params, shell, closet, vent, door-swing-arc, geometry]

# Dependency graph
requires:
  - phase: 03-furniture-primitives-first-on-brand-render
    provides: furniture modules (desk, alex, maker, shelving) and overview.scad scene compositor

provides:
  - CLOSET_W/D/H/X/Y and VENT_W/H/X param stubs in params.scad (all // ESTIMATED)
  - Corrected door/window orientation comments (west/east wall) in params.scad
  - Closet-footprint OUTLET guard replacing old door-void guard
  - wall_west() with door cutout; wall_east() with window cutout
  - wall_north() and wall_south() as plain slabs
  - closet_block() additive module at SW corner
  - vent_mark() floor-level south-wall annotation
  - door_swing_arc() quarter-circle render-only annotation in overview.scad
  - Updated PNGs showing the orientation flip (door west, window east, desk south)

affects:
  - 04-02 (Makefile check-measured gate and docs/measurement-worksheet)
  - 04-03 (replaces // ESTIMATED with measured values)
  - Phase 6 (closet_block sits on WALL_T; connector stubs on all four walls)

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Side-wall cutout axis convention: wall_west/east use cube([WALL_T, ROOM_D, ROOM_H]); cutouts use y-position with x-pierce (-1 overshoot)
    - Additive closet_block() module (ADR-003: interior block, not a cutout or polygon)
    - Inline render-only constants (VENT_SILL_Z, VENT_DEPTH) kept in shell.scad, not params.scad
    - door_swing_arc(): linear_extrude + difference of two circles + quadrant clip in overview.scad

key-files:
  created: []
  modified:
    - params.scad
    - models/shell.scad
    - models/overview.scad
    - renders/floor-plan.png
    - renders/perspective.png

key-decisions:
  - "CLOSET/VENT params added as stubs (// ESTIMATED); real values deferred to 04-03 after physical measurement"
  - "door_swing_arc placed in overview.scad (not shell.scad) to preserve ADR-003 no-linear_extrude gate on shell"
  - "DESK_Y repositioned to south side (~WALL_T) in params.scad to match as-is orientation; Alex stays north"

patterns-established:
  - "Side-wall cutout axis: translate([-1, Y_OFFSET, Z]) for wall_west/east (y-position, x-pierce)"
  - "Additive interior block via closet_block() — ADR-003 composable-shell, never monolithic polygon"
  - "Render-only inline constants (VENT_SILL_Z, VENT_DEPTH) live in consuming .scad, not params.scad"

requirements-completed: [BFOR-02]

# Metrics
duration: 15min
completed: 2026-06-27
---

# Phase 4 Plan 01: As-Is Layout — Room Reorientation Summary

**Reoriented OpenSCAD room model to as-is geometry: door on west wall, window on east, SW closet block, south-wall vent mark, desk repositioned south-center, door swing arc annotation added**

## Performance

- **Duration:** ~15 min
- **Started:** 2026-06-27
- **Completed:** 2026-06-27
- **Tasks:** 3
- **Files modified:** 5 (params.scad, models/shell.scad, models/overview.scad, 2 PNGs)

## Accomplishments

- Added 8 new param stubs (CLOSET_W/D/H/X/Y, VENT_W/H/X) all marked // ESTIMATED; check-estimated: PASSED with 43 dims
- Reoriented shell.scad: wall_west now has door cutout, wall_east has window cutout, north/south are plain slabs; closet_block() and vent_mark() added as interior annotative modules
- Added door_swing_arc() in overview.scad and updated scene() to as-is furniture layout; both PNGs regenerated with visible orientation flip (facets 222 → 426 with arc geometry)

## Task Commits

1. **Task 1: Add CLOSET_*/VENT_* param blocks and correct orientation comments** - `a443de8` (feat)
2. **Task 2: Reorient walls and add closet_block + vent_mark in shell.scad** - `51e75b0` (feat)
3. **Task 3: Reposition furniture as-is and add door swing arc in overview.scad** - `a3391f9` (feat)

## Files Created/Modified

- `params.scad` - Added CLOSET_*/VENT_* blocks; corrected DOOR/WINDOW orientation comments; updated furniture position comments; replaced OUTLET guard
- `models/shell.scad` - Reoriented cutouts (door→west, window→east); plain north/south slabs; closet_block() + vent_mark() modules; room() compositor updated
- `models/overview.scad` - door_swing_arc() module; scene() updated with as-is furniture comments and door arc placement
- `renders/floor-plan.png` - Regenerated: orientation flip visible (door/window relocated)
- `renders/perspective.png` - Regenerated: as-is geometry with door swing arc

## Decisions Made

- door_swing_arc() placed in overview.scad (not shell.scad) to keep the ADR-003 no-linear_extrude gate on shell.scad clean. The arc is a render-only scene annotation, not structural shell geometry.
- DESK_Y changed from 3300 (north wall) to 150 (~WALL_T, south side) to reflect the as-is desk position; final coordinates land in 04-03.
- CLOSET_X and CLOSET_Y set to 150 (= WALL_T) as placeholder — closet sits flush against the SW inner corner.

## Deviations from Plan

None — plan executed exactly as written. All acceptance criteria met on first attempt.

## Issues Encountered

None.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness

- params.scad has all structural CLOSET_*/VENT_* stubs ready for Phase 04-03 measurement replacement
- shell.scad models the correct as-is topology (door west, window east, SW closet, south vent)
- renders prove orientation flip is visible — valid as a pulse-ready before-state artifact
- 04-02 (Makefile check-measured gate + measurement worksheet) can proceed independently

---
*Phase: 04-measurement-refinement-as-is-layout*
*Completed: 2026-06-27*
