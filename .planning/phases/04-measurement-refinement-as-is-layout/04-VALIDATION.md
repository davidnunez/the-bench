---
phase: 04
slug: measurement-refinement-as-is-layout
status: planned
nyquist_compliant: true
wave_0_complete: false
created: 2026-06-27
---

> `nyquist_compliant: true` — every executable task maps to an automated Make/grep/render
> check or a Wave 0 dependency (see Per-Task Verification Map). `wave_0_complete` stays
> `false` until execution builds the `check-measured` gate (plan 04-02, Wave 1).

# Phase 04 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.
> This is an OpenSCAD CAD phase — "tests" are Make gates, grep assertions, and
> render diffs, not a unit-test framework. The verification surface is the
> Makefile + `scripts/check-*.py` helpers + committed render PNGs.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | GNU Make + Python check scripts + OpenSCAD CLI (F6 render) |
| **Config file** | `Makefile` (targets: `verify`, `renders`); `scripts/check-*.py` |
| **Quick run command** | `make verify` |
| **Full suite command** | `make renders && make verify` |
| **Estimated runtime** | ~30–90 seconds (Manifold backend; both PNGs render in seconds) |

---

## Sampling Rate

- **After every task commit:** Run `make verify` (syntax + estimated/measured gate + geometry guards)
- **After every plan wave:** Run `make renders && make verify` (regenerate PNGs, confirm F6 OK)
- **Before `/gsd:verify-work`:** `grep -c "// ESTIMATED" params.scad` must equal `0`; both render PNGs regenerated with a visible git diff
- **Max feedback latency:** ~90 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 04-01-01 | 01 | 1 | BFOR-01 | — | N/A (local CAD, no network/data) | gate | `python3 scripts/check-measured.py` (asserts 0 `// ESTIMATED`) | ❌ W0 (new gate) | ⬜ pending |
| 04-01-02 | 01 | 1 | BFOR-01 | — | N/A | grep | `test "$(grep -c '// ESTIMATED' params.scad)" -eq 0` | ✅ | ⬜ pending |
| 04-02-01 | 02 | 2 | BFOR-02 | — | N/A | render | `make renders` exits 0 with `F6 OK: facets>0` for both PNGs | ✅ | ⬜ pending |
| 04-02-02 | 02 | 2 | BFOR-02 | — | N/A | geometry guard | `make verify` — openings/vent/outlet sit on solid wall (assert helper) | ✅ / ❌ W0 | ⬜ pending |
| 04-02-03 | 02 | 2 | BFOR-02 | — | N/A | visual | `git diff --stat renders/` shows changed PNGs (measurement is observable) | ✅ | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*
*Task IDs are indicative — the planner sets the authoritative IDs/waves in PLAN.md.*

---

## Wave 0 Requirements

- [ ] `scripts/check-measured.py` — new gate asserting **zero** `// ESTIMATED` markers remain in `params.scad` (inverts the existing `check-estimated` gate, which currently asserts every dim HAS the marker and would produce ~35 false failures post-measurement)
- [ ] `Makefile` `verify` target updated to depend on `check-measured` instead of `check-estimated` (or to switch gates by phase)
- [ ] Geometry-guard assertion that reoriented openings (door→west, window→east), the south-wall vent mark, and outlet marks sit on solid wall, never floating in a void (re-derived guards per D-14)

*OpenSCAD render success (`F6 OK`) already exists as infrastructure; the measurement gate inversion is the one genuinely new piece of validation infrastructure.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Physical room measured once | BFOR-01 | Requires David with a tape measure in the physical office; cannot be automated | Fill the grouped measurement worksheet for every `// ESTIMATED` marker; reconcile values against `04-room-sketch.jpeg` and photos before transcribing into `params.scad` |
| As-is orientation matches reality | BFOR-02 | Visual/spatial judgment vs. the hand sketch | Compare regenerated perspective + top-down render PNGs against `04-room-sketch.jpeg`: door on west, window on east, vent south floor-level, closet protruding from SW corner, Alex north, desk south-center |

*Furniture positions are intentionally approximate (D-08/D-10) — do NOT fail validation on imprecise furniture placement; only sizes and vent/outlet locations must be accurate.*

---

## Validation Sign-Off

- [ ] Every task has an `<automated>` Make/grep/render check or a Wave 0 dependency
- [ ] Sampling continuity: no 3 consecutive tasks without an automated check
- [ ] Wave 0 covers the `check-measured` gate inversion + geometry guards
- [ ] No watch-mode flags (single-shot `make` invocations only)
- [ ] Feedback latency < 90s
- [x] `nyquist_compliant: true` set in frontmatter — every task maps to an automated check or Wave 0 dep

**Approval:** approved 2026-06-27 (plan-checker PASS after research-resolution fix)
