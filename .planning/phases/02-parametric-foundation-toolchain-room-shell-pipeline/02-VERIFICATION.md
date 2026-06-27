---
phase: 02-parametric-foundation-toolchain-room-shell-pipeline
verified: 2026-06-27T21:30:00Z
status: passed
score: 12/12 must-haves verified
overrides_applied: 0
re_verification: false
---

# Phase 02: Parametric Foundation — Toolchain + Room Shell + Pipeline Verification Report

**Phase Goal:** OpenSCAD installed and pinned, params.scad with estimated dims, room shell renderable, Makefile pipeline produces committed PNGs (Parametric Foundation — Toolchain + Room Shell + Pipeline)
**Verified:** 2026-06-27T21:30:00Z
**Status:** PASSED
**Re-verification:** No — initial verification

---

## Goal Achievement

### Observable Truths

| #  | Truth | Status | Evidence |
|----|-------|--------|---------|
| 1  | params.scad exists at repo root and is the single place to change a room dimension | VERIFIED | File present; all 14 dims centralised; consumed exclusively via `include <../params.scad>` in shell.scad |
| 2  | Every room dimension in params.scad carries a `// ESTIMATED` marker | VERIFIED | `python3 scripts/check-estimated.py` exits 0: "PASSED: 14 dimensions all marked // ESTIMATED" |
| 3  | Every COLOR_* constant in params.scad is provably equal to design-system/tokens.yaml | VERIFIED | `python3 scripts/sync-colors.py --check` exits 0: "PASSED: COLOR_* block in params.scad matches design-system/tokens.yaml" |
| 4  | params.scad is leaf-level — it includes/uses nothing (ADR-001) | VERIFIED | `! grep -qE '^\s*(include\|use)\s*<' params.scad` passes; no include/use found |
| 5  | A stranger cloning the repo can reproduce the exact toolchain in one documented step | VERIFIED | README has `git clone --recursive` + `git submodule update --init --recursive` + `brew install --cask openscad@snapshot`; bare cask explicitly forbidden with reason |
| 6  | BOSL2 and QuackWorks are pinned git submodules under models/lib and resolvable via OPENSCADPATH | VERIFIED | `.gitmodules` contains both entries; `models/lib/BOSL2/std.scad` present; `export OPENSCADPATH` in Makefile; `make renders` exits 0 |
| 7  | BOSL2 is pinned to tag v2.0.745; QuackWorks is pinned to an exact main-branch commit SHA | VERIFIED | `git -C models/lib/BOSL2 describe --tags` = `v2.0.745`; `git submodule status` shows `5786cbf...` (BOSL2) and `61231295...` (QuackWorks); no `+`/`-` dirty markers |
| 8  | Running `make renders` produces a top-down floor-plan PNG and a perspective PNG of the room shell with no GUI step | VERIFIED | `make renders` exits 0; `renders/floor-plan.png` (1200×1200) and `renders/perspective.png` (1600×1200) both present and non-empty |
| 9  | The committed PNGs are true F6 (Manifold) renders, not F5 previews | VERIFIED | Re-render confirmed: both PNGs print `F6 OK: facets=116` from `--summary geometry` inline assertion; `--render --backend Manifold --hardwarnings` flags confirmed in Makefile; `! grep -q -- '--preview' Makefile` passes |
| 10 | models/shell.scad is a composable shell (per-wall modules + connector stub), never a monolithic linear_extrude | VERIFIED | All four `module wall_(north\|south\|east\|west)` present; `connector_female` PHASE-6-STUB on each; no `linear_extrude` found |
| 11 | models/shell.scad includes params.scad (never use) and renders non-empty geometry | VERIFIED | `include <../params.scad>` on line 17; `! grep -rnE 'use\s*<[^>]*params\.scad' --include='*.scad' .` passes; facets=116 confirms non-empty geometry |
| 12 | The room shell uses base tones only — no Signal Path type ink is used decoratively | VERIFIED | `! grep -qE 'COLOR_(SIGNAL\|PROBE\|PULSE\|BROADCAST\|MODULE\|CADENCE\|COMPONENT\|SCHEMATIC)' models/shell.scad` passes |

**Score:** 12/12 truths verified

---

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `params.scad` | Single source of truth: estimated dims + SCALE=1/25 + $fn + COLOR_* block | VERIFIED | Leaf-level, 14 ESTIMATED dims, SCALE=1/25, $fn=12, machine-managed COLOR_* block between BEGIN/END markers |
| `scripts/sync-colors.py` | tokens.yaml → COLOR_* managed block codegen with --check mode | VERIFIED | `yaml.safe_load` only (no `yaml.load(`); lambda replacement in splice(); hex validation via `_HEX_RE`; `--check` mode exits 0/1; wired as `make sync-colors` and `make sync-colors-check` |
| `scripts/check-estimated.py` | Standalone assertion: every dimension line carries // ESTIMATED | VERIFIED | failures[] accumulation; PASSED/FAILED contract; skips SCALE/$fn/GENERATED COLORS block; wired into `make verify` via `verify: check-estimated` dependency |
| `.gitmodules` | Committed submodule registry for BOSL2 + QuackWorks under models/lib | VERIFIED | Both submodule entries present from canonical orgs (BelfrySCAD, AndyLevesque) |
| `models/lib/BOSL2` | Pinned BOSL2 v2.0.745 | VERIFIED | `git -C models/lib/BOSL2 describe --tags` = `v2.0.745`; `std.scad` present |
| `models/lib/QuackWorks` | Pinned QuackWorks main-HEAD SHA | VERIFIED | Pinned to `61231295ea08c302eff32051769113c48cbda255` |
| `README.md` | One-command reproducible setup docs + repo tree | VERIFIED | Contains `openscad@snapshot`, `submodule update --init`, `models/lib`; no `model/furniture` typo; Phase 2 row active; `check-estimated.py` documented |
| `models/shell.scad` | Composable room shell: floor_base() + wall_north/south/east/west() + door/window cutouts + outlet marks + room() | VERIFIED | All modules present; DOOR_/WINDOW_/OUTLET_ params referenced; `include <../params.scad>` first line; no BOSL2; no hardcoded dims |
| `Makefile` | Real renders target (F6/Manifold + facets>0 gate) + OPENSCADPATH export + verify/sync-colors/sync-colors-check/check-estimated targets | VERIFIED | `--render --backend Manifold --hardwarnings`; `--summary geometry` + Python `facets>0` assertion on both PNGs; `export OPENSCADPATH`; all targets wired; `clean` removes SUMMARY_DIR |
| `renders/floor-plan.png` | Committed top-down orthographic F6 render (1200×1200) | VERIFIED | PNG image data, 1200×1200, facets=116 |
| `renders/perspective.png` | Committed 3/4 perspective F6 render (1600×1200) | VERIFIED | PNG image data, 1600×1200, facets=116 |

---

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `models/shell.scad` | `params.scad` | `include <../params.scad>` | WIRED | Line 17 of shell.scad; all constants visible; `use` path blocked by `make verify` grep gate |
| `Makefile renders target` | `openscad --render --backend Manifold --hardwarnings` | headless CLI + `--summary geometry facets>0` assertion | WIRED | Both PNG recipes emit `F6 OK: facets=N`; no `--preview` anywhere in Makefile |
| `params.scad COLOR_* block` | `design-system/tokens.yaml` | `scripts/sync-colors.py (yaml.safe_load → regex splice between BEGIN/END markers)` | WIRED | `make sync-colors-check` exits 0; `python3 scripts/sync-colors.py --check` exits 0 |
| `make verify` | `scripts/check-estimated.py` | `verify: check-estimated` Makefile dependency | WIRED | `make verify` outputs "ESTIMATED-marker gate ... PASSED" before proceeding to grep gates |
| `OPENSCADPATH` | `models/lib/BOSL2/std.scad` | `export OPENSCADPATH := $(PWD)/models/lib` in Makefile | WIRED | `make renders` resolves library path; `std.scad` present |

---

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|-------------------|--------|
| `models/shell.scad` | ROOM_W, ROOM_D, ROOM_H, WALL_T, DOOR_*, WINDOW_*, OUTLET_* | `params.scad` via `include <../params.scad>` | Yes — 14 numeric constants, all ESTIMATED-marked | FLOWING |
| `scripts/sync-colors.py` | COLOR_* block | `design-system/tokens.yaml` via `yaml.safe_load` | Yes — 11 active constants + 2 commented reserved inks | FLOWING |
| `renders/floor-plan.png` | geometry.facets | OpenSCAD Manifold `--render` of `models/shell.scad` | Yes — facets=116 from actual solid geometry | FLOWING |

---

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| 14 room dimensions carry `// ESTIMATED` | `python3 scripts/check-estimated.py` | "PASSED: 14 dimensions all marked // ESTIMATED" | PASS |
| COLOR_* block matches tokens.yaml | `python3 scripts/sync-colors.py --check` | "PASSED: COLOR_* block in params.scad matches design-system/tokens.yaml" | PASS |
| All structural grep gates green | `make verify` | "── verify: PASSED ─" | PASS |
| make renders produces PNGs with F6 proof | `make renders` (forced re-render via `touch models/shell.scad`) | `F6 OK: facets=116` for both PNGs; both files present at correct dimensions | PASS |
| OpenSCAD snapshot version installed | `openscad --version` | `OpenSCAD version 2026.06.12` | PASS |
| BOSL2 pinned to v2.0.745 | `git -C models/lib/BOSL2 describe --tags` | `v2.0.745` | PASS |
| Submodules clean (no dirty markers) | `git submodule status` | Both at fixed commits, no `+`/`-` prefix | PASS |

---

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|------------|-------------|--------|---------|
| CODE-01 | 02-02-PLAN.md, 02-03-PLAN.md | OpenSCAD toolchain installed and pinned — `openscad@snapshot` + BOSL2 + QuackWorks submodule — reproducible via one-command setup | SATISFIED | Binary at 2026.06.12; submodules pinned to tag/SHA; README documents clone+install; OPENSCADPATH exported in Makefile |
| CODE-02 | 02-01-PLAN.md | `params.scad` is the single source of truth for room dimensions, seeded with estimated values; `include` never `use` | SATISFIED | 14 ESTIMATED dims; `check-estimated` exits 0; `sync-colors-check` exits 0; leaf-level confirmed; `include` propagation gate in `make verify` |
| CODE-03 | 02-03-PLAN.md | Parametric room shell (walls, door, window, outlets) modeled from `params.scad` | SATISFIED | All four wall modules present; door/window cutouts via `difference()`; outlet_mark() annotation; no hardcoded dims |
| CODE-05 | 02-03-PLAN.md | One-command render pipeline (Makefile) produces committed top-down floor-plan + perspective PNGs via F6/Manifold | SATISFIED | `make renders` exits 0; both PNGs at correct sizes; `F6 OK: facets=116`; `--preview` absent from Makefile |

---

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `models/shell.scad` | 31, 44, 57, 65 | `PHASE-6-STUB` on `connector_female` parameter | INFO | Intentional per ADR-003; connector_female is a boolean that resolves to `true` but is never read in the module body — no effect on current rendering; explicitly references Phase 6 as the resolution. Not an unresolved debt marker. |

No `TBD`, `FIXME`, or `XXX` markers found in any file modified by this phase.

**Code Review Finding WR-01 (deferred by design, not a gap):**
The floor slab and walls share z=0 so the "finished floor" surface is at z=WALL_T (150 mm), making all above-floor heights systematically off by WALL_T. This was discovered in the code review (02-REVIEW.md: WR-01) and **deliberately deferred to Phase 4** by the user because it is entangled with real measured dims (Phase 4) and print thresholds (Phase 6). The renders are visually correct as proof-of-work; the geometry will be corrected when real dimensions arrive. WR-02 through WR-06 from the code review were all fixed before this verification ran.

---

### Human Verification Required

The camera framing verification was completed during phase execution: Task 3 of Plan 02-03 (checkpoint:human-verify) — user inspected both committed PNGs and approved framing as-is. No `--camera` angle adjustments were required. No outstanding human verification items remain.

---

### Gaps Summary

No gaps. All 12 must-have truths are VERIFIED, all artifacts exist and are substantive and wired, all behavioral spot-checks pass, and no blocker anti-patterns exist. The phase goal is achieved.

---

_Verified: 2026-06-27T21:30:00Z_
_Verifier: Claude (gsd-verifier)_
