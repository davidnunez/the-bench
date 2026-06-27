# Phase 4: Measurement Refinement + As-Is Layout - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions captured in CONTEXT.md — this log preserves the discussion.

**Date:** 2026-06-27
**Phase:** 04-measurement-refinement-as-is-layout
**Mode:** discuss (default)
**Areas discussed:** Closet-jut geometry, Air vent & fixtures, Measurement workflow, Furniture fidelity & guards

## Area selection

User selected all four offered gray areas, and volunteered: "I have photos of the room
if that is helpful — I can also provide a rough sketch." A hand sketch was provided
(`04-room-sketch.jpeg`).

## Closet-jut geometry

- **Options presented:** (1) Model jut via wall segments · (2) Bounding-box only now, jut later · (3) Footprint polygon.
- **Selection:** Option 1 — model via wall segments.
- **Clarification:** "Not so much an alcove but more like a rectangle that extends into
  the room." → Closet is a solid box protruding into the SW corner, not a wall cutout.
- **Captured:** D-01, D-02, D-03.

## As-is orientation (surfaced from the sketch)

- The sketch revealed the estimated model's orientation is wrong: door is on the **west**
  wall (currently south), window on the **east** wall (currently north), vent on the
  **south** wall, Alex on **north**, desk **south-center**.
- **Captured:** D-04, D-05. Measurement is a reorientation + resize, not a pure resize.

## Air vent & fixtures

- **Options presented:** (1) Render-only annotations (outlet_mark pattern) · (2) Air vent only · (3) Skip all.
- **Selection (free text):** "The intent is to locate these on the dollhouse as well — so
  as I'm moving furniture physically around the model, I will know where the vents and
  outlets are." → Vents AND outlets as physical locators that survive the print.
- **Captured:** D-06, D-07.

## Measurement workflow

- **Options presented:** (1) Worksheet + photos/sketch reconciliation · (2) Worksheet, one pass · (3) Freeform.
- **Selection:** Option 1, with addition: "Model doesn't really need to precisely position
  all furniture — though it should provide separate printable models, correctly sized
  (and ideally matching structure) that I can place inside the shell."
- **Captured:** D-08, D-09, D-11, D-12, D-13.

## Furniture fidelity & guards

- **Options presented:** (1) Exact, keep formulas · (2) Exact, hardcode · (3) Approximate is fine.
- **Selection (free text):** "3 — and again, the furniture should be modular, generally."
- **Captured:** D-08, D-09, D-10, D-14.

## Scope notes

- Standalone furniture print/export → deferred to Phase 6.
- Relaxed ROADMAP success criterion #3 (furniture positions) to approximate positions +
  accurate sizes + accurate vent/outlet locations (D-10).
