---
phase: 03-furniture-primitives-first-on-brand-render
verified: 2026-06-27T19:00:00Z
status: passed
score: 12/12 must-haves verified
overrides_applied: 0
re_verification: false
---

# Phase 3: Furniture Primitives + First On-Brand Render — Verification Report

**Phase Goal:** As a builder working in public, I want to ship the Bench's before-state rendered on-brand inline in the README, so that a stranger who finds the repo wants to follow along.
**Verified:** 2026-06-27
**Status:** PASSED
**Re-verification:** No — initial verification

---

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | A stranger viewing README on GitHub sees the before-state rendered inline with zero build step | VERIFIED | README.md lines 115+118: `![...](renders/floor-plan.png)` and `![...](renders/perspective.png)` — bare relative paths, no `./` prefix, GitHub-safe |
| 2 | The committed renders show all furniture (desk, two Alex units, maker bench, shelving) inside the room shell | VERIFIED | overview.scad composes all four modules into `scene()`; renders/floor-plan.png (22KB) and renders/perspective.png (49KB) are non-empty |
| 3 | The renders use the brand palette (cream walls/floor, near-black furniture) without any manual color override | VERIFIED | All four furniture modules use `COLOR_INK` constant; `grep -n '#'` on furniture files returns no literal hex; `make sync-colors-check` exits 0 |
| 4 | `make renders` regenerates both PNGs from overview.scad via F6/Manifold (facets>0) | VERIFIED | Re-run produced `F6 OK: facets=200` for both PNGs — exceeds Phase 2 baseline of 116; `--render --backend Manifold --hardwarnings` confirmed in Makefile |
| 5 | All furniture dimensions remain `// ESTIMATED` (measurement is Phase 4) | VERIFIED | `python3 scripts/check-estimated.py` exits 0 — "PASSED: 35 dimensions all marked // ESTIMATED" |
| 6 | Each furniture piece is a reusable parametric module driven by params.scad constants | VERIFIED | desk.scad, alex-unit.scad, maker-bench.scad, shelving.scad — all four exist with correct `include <../../params.scad>` and no bare top-level calls |
| 7 | Every furniture module uses COLOR_INK from params.scad (ADR-004) | VERIFIED | All four furniture files: `color(COLOR_INK) cube(...)` — no literal hex, no use of type-ink colors |
| 8 | `make verify` exits 0 with all structural gates passing | VERIFIED | `make verify` exits 0; gates cover include-not-use (ADR-001), composable shell (ADR-003), Makefile F6 gate, all four furniture file existence, overview.scad, README embed paths |
| 9 | `make validate && make sync-colors-check` exit 0 | VERIFIED | Both confirmed: tokens.yaml lint (8 types), COLOR_* block matches tokens.yaml |
| 10 | overview.scad wires all four furniture modules into scene() | VERIFIED | `use <furniture/{desk,alex-unit,maker-bench,shelving}.scad>` present; scene() calls all five pieces (desk + 2 alex + maker + shelving) with WALL_T z-offset |
| 11 | A human confirmed the furniture reads cleanly on-brand in the committed perspective render | VERIFIED | 03-03-SUMMARY.md records human approval (after in-checkpoint layout fix commit e8c2306 repositioned furniture out of the occluded south-wall strip) |
| 12 | A human confirmed both renders display inline on the GitHub README with zero build step | VERIFIED | 03-03-SUMMARY.md: user confirmed on-brand and visible; renders re-verified green post-fix |

**Score:** 12/12 truths verified

---

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `models/furniture/desk.scad` | `module standing_desk` with COLOR_INK | VERIFIED | 22 lines; `include <../../params.scad>`; `color(COLOR_INK) cube([w,d,h])`; no top-level call |
| `models/furniture/alex-unit.scad` | `module alex_unit` with COLOR_INK | VERIFIED | 23 lines; same pattern; IKEA dims ALEX_W/D/H |
| `models/furniture/maker-bench.scad` | `module maker_bench` with COLOR_INK | VERIFIED | 22 lines; same pattern; MAKER_W/D/H |
| `models/furniture/shelving.scad` | `module shelving_unit` with COLOR_INK | VERIFIED | 22 lines; same pattern; SHELF_W/D/H |
| `models/overview.scad` | scene compositor — room() + all four furniture types | VERIFIED | 40 lines; includes params.scad; uses shell.scad + all 4 furniture files; `module scene()`; top-level `scene();` call |
| `params.scad` | DESK_*, ALEX_*, MAKER_*, SHELF_* constants all // ESTIMATED | VERIFIED | 35 dimensions total, all marked // ESTIMATED; COLOR_* managed block intact |
| `Makefile` | OVERVIEW_SCAD var, FURNITURE_SCAD wildcard, verify gates for all 4 furniture files | VERIFIED | Lines 30-31 define vars; render recipes use OVERVIEW_SCAD; verify target asserts all 4 furniture files + overview.scad + README embeds |
| `README.md` | "Current State" section with two inline image embeds, bare relative paths | VERIFIED | Lines 108-118: section exists; both embeds use `renders/X.png` (no `./` prefix); visible without build step |
| `renders/floor-plan.png` | Non-empty F6 render with furniture geometry | VERIFIED | 22,301 bytes; F6 facets=200 confirmed by make renders gate |
| `renders/perspective.png` | Non-empty F6 render with furniture geometry | VERIFIED | 49,059 bytes; F6 facets=200 confirmed by make renders gate |

---

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `models/overview.scad` | `models/furniture/desk.scad` | `use <furniture/desk.scad>` | WIRED | Line 13 of overview.scad confirmed |
| `models/overview.scad` | `models/furniture/alex-unit.scad` | `use <furniture/alex-unit.scad>` | WIRED | Line 14 of overview.scad confirmed |
| `models/overview.scad` | `models/furniture/maker-bench.scad` | `use <furniture/maker-bench.scad>` | WIRED | Line 15 of overview.scad confirmed |
| `models/overview.scad` | `models/furniture/shelving.scad` | `use <furniture/shelving.scad>` | WIRED | Line 16 of overview.scad confirmed |
| `models/furniture/*.scad` (all 4) | `params.scad` | `include <../../params.scad>` | WIRED | All four files confirmed; two-levels-up path correct for `models/furniture/` location |
| `Makefile` render recipes | `models/overview.scad` | `OVERVIEW_SCAD := models/overview.scad` | WIRED | Lines 30, 73, 91; both render recipes use `$(OVERVIEW_SCAD)` as source argument |
| `README.md` | `renders/floor-plan.png` | inline markdown `![...](renders/floor-plan.png)` | WIRED | Line 115; file non-empty (22KB) |
| `README.md` | `renders/perspective.png` | inline markdown `![...](renders/perspective.png)` | WIRED | Line 118; file non-empty (49KB) |

---

### Data-Flow Trace (Level 4)

Not applicable for this phase. The "data" is OpenSCAD geometry — the render pipeline (OpenSCAD CLI → PNG) is not a web component or API. The F6 facets>0 gate serves as the equivalent data-flow proof: geometry flows from params.scad constants through furniture modules into overview.scad into the rendered PNG. Facets=200 confirms the chain is not hollow.

---

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| `make verify` passes all structural gates | `make verify` | exit 0, all gates green | PASS |
| `make renders` regenerates PNGs via F6/Manifold | `touch params.scad && make renders` | exit 0; `F6 OK: facets=200` for both PNGs | PASS |
| `python3 scripts/check-estimated.py` passes for all 35 dims | `python3 scripts/check-estimated.py` | exit 0; "PASSED: 35 dimensions all marked // ESTIMATED" | PASS |
| `make sync-colors-check` passes | `make sync-colors-check` | exit 0; COLOR_* block matches tokens.yaml | PASS |
| `make validate` passes | `make validate` | exit 0; types OK (8 types) | PASS |
| No literal hex colors in furniture modules | `grep -n '#' models/furniture/*.scad` | no output | PASS |
| No bare top-level module calls in furniture files | `grep -nE '^[a-z_]+\(\)' models/furniture/*.scad` | no matches | PASS |
| README embed paths are GitHub-safe (no leading `./`) | `grep -n 'renders/' README.md` | lines 115, 118: `renders/floor-plan.png`, `renders/perspective.png` — no `./` | PASS |

---

### Probe Execution

No probe scripts declared or applicable for this phase. Gates run above serve as the equivalent.

---

### Requirements Coverage

| Requirement | Description | Status | Evidence |
|-------------|-------------|--------|----------|
| SPINE-02 | First public proof-of-work (committed render) shipped before room is measured | SATISFIED | renders/floor-plan.png and renders/perspective.png committed; all furniture dimensions still `// ESTIMATED`; README embeds visible on GitHub without build step |
| CODE-04 | Furniture & zone primitives (desk, Alex units, maker bench, shelving) modeled as reusable modules | SATISFIED | All four modules exist in models/furniture/; each is a named parametric module with no top-level call; all wired into overview.scad |
| DSGN-02 | Renders apply the brand palette so even early renders are on-brand and shareable | SATISFIED | All furniture uses `COLOR_INK` (#1a1820 near-black) from the COLOR_* managed block; room shell uses COLOR_PAPER/COLOR_SURFACE; human approved visual quality in 03-03 |

---

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `README.md` | 72-73 | "What's in the Repo" tree lists only `desk.scad` under `models/furniture/`; alex-unit.scad, maker-bench.scad, shelving.scad not listed | INFO | Cosmetic only. Plan 03-01 Task 2 required adding only `desk.scad` and `overview.scad` to the tree; Plan 03-02 did not extend this requirement. Functional goal (stranger sees renders) is fully met. No gate tests the tree contents. |

No TBD, FIXME, or XXX markers found in any phase-modified file.

---

### Human Verification Required

None. The one human-required check (visual confirmation of on-brand renders + GitHub inline display) was executed as the blocking 03-03 checkpoint and approved. The approval is recorded in 03-03-SUMMARY.md, including the in-checkpoint layout fix (commit e8c2306) that repositioned furniture from the occluded south-wall strip into the camera-visible zone.

---

### Forward-Looking Gap (from 03-03-SUMMARY.md — not a phase blocker)

The uniform COLOR_INK (near-black) on all furniture makes pieces blend into a single mass in the perspective render. This is intentional under ADR-004 (base tones only for v1). The right fix is faithful furniture modeling (drawer faces, legs, work surfaces) in a future phase — not type-ink colors. Logged for future planning; does not affect Phase 3 goal achievement.

---

### Gaps Summary

No gaps. All 12 must-haves verified. All five automated gates pass. Human checkpoint approved. Phase goal is achieved: a stranger visiting the repo sees a furnished before-state room rendered on-brand, inline in the README, without any build step.

---

_Verified: 2026-06-27_
_Verifier: Claude (gsd-verifier)_
