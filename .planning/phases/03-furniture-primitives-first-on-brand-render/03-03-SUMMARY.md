---
phase: 03-furniture-primitives-first-on-brand-render
plan: "03"
subsystem: render-pipeline
tags: [openscad, renders, human-verify, checkpoint, DSGN-02, SPINE-02]
dependency_graph:
  requires: [03-02-PLAN.md]
  provides: [human-visual-signoff]
  affects: [params.scad, models/overview.scad, renders/floor-plan.png, renders/perspective.png]
tech_stack:
  added: []
  patterns: [human-verify-checkpoint]
key_files:
  created: []
  modified:
    - params.scad
    - models/overview.scad
    - renders/floor-plan.png
    - renders/perspective.png
decisions:
  - "Human verify caught a real defect the automated facets>baseline gate could not: furniture was clustered/overlapping in the low-Y strip against the south wall, and that strip is occluded by the south wall at the Phase-2 perspective camera angle — so the hero render read as an EMPTY room."
  - "Fix applied in-checkpoint (user authorized 'fix now'): re-laid furniture to non-overlapping, camera-visible ESTIMATED positions — desk + two Alex units along the north wall, maker bench as a centre island, shelving on the west side. Geometry unchanged (facets=200); only positions moved. Commit e8c2306."
  - "Camera left unchanged — repositioning furniture out of the occluded south strip was sufficient; the Phase-2-approved camera now frames the furnished room."
  - "User approved the corrected renders as on-brand and visible inline."
gaps:
  - "User note: near-black (COLOR_INK) on every piece makes the furniture blend together as one mass. Not fixed here — ADR-004 mandates base tones only for v1. Differentiation should come from modeling the actual furniture more faithfully (drawer faces, legs, surfaces) in a future phase rather than from adding type-ink colors. Captured as forward-looking gap."
metrics:
  completed: "2026-06-27"
  tasks: 1
  files: 4
---

# Phase 03 Plan 03: Capstone Visual Sign-Off Summary

**One-liner:** Human eyes-on checkpoint confirmed the before-state render is on-brand and the furniture is visible — and caught that the original layout left the perspective hero render looking empty (furniture clustered + occluded), which was fixed in-checkpoint.

## Tasks Completed

### Task 1: Confirm the before-state render is on-brand and visible on GitHub (human-verify, blocking)

- **Outcome:** Approved (after an in-checkpoint fix).
- **What the human caught:** The perspective render — the first image a stranger sees — showed an empty room. All five furniture pieces were clustered in the low-Y strip against the south/door wall and overlapped each other (desk⇄maker-bench, maker-bench⇄Alex). That strip is occluded by the 2400mm-tall south wall at the Phase-2 perspective camera angle, so none of the furniture was visible in the hero shot. The automated `facets>baseline` gate (facets=200) proved the geometry composed in, but could not assert it was *in frame* — exactly the human-only half of DSGN-02/SPINE-02.
- **Fix (commit e8c2306):** Re-laid the furniture to non-overlapping, camera-visible ESTIMATED positions:
  - Standing desk → north wall, west side
  - Two Alex units → north wall, east of the window
  - Maker bench → free-standing centre island
  - Shelving → west side, between bench and desk
  All axis-aligned, all inside the interior envelope (x 150–3450, y 150–4050), geometry unchanged (facets=200), all dimensions still `// ESTIMATED`. Gates re-run green: `check-estimated` (35 dims), `make verify`, `make sync-colors-check`, `make renders`.
- **Re-verified visually:** Perspective now shows the furnished room; floor-plan shows all four groups cleanly separated. User confirmed on-brand and visible.

## Forward-looking gap

The user noted the uniform near-black furniture blends into a single mass. This is intentional under ADR-004 (base tones only for v1) — the right fix is faithful furniture modeling (drawer faces, legs, work surfaces) in a later phase, not type-ink colors. Logged for future planning.

## Self-Check: PASSED
