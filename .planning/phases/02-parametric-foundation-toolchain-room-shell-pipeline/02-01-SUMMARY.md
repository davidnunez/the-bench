---
phase: 02-parametric-foundation-toolchain-room-shell-pipeline
plan: 01
subsystem: infra
tags: [openscad, params, tokens, sync-colors, check-estimated, yaml, python]

requires:
  - phase: 01-public-spine-design-system-adrs
    provides: design-system/tokens.yaml (brand color snapshot), ADR-001 (include vs use + $fn convention), ADR-002 (1:25 doll-house scale), ADR-004 (semantic color integrity)

provides:
  - params.scad at repo root — leaf-level single source of truth for room dims + SCALE + $fn + COLOR_* block
  - scripts/sync-colors.py — tokens.yaml → COLOR_* managed block codegen with --check verification mode
  - scripts/check-estimated.py — standalone assertion: every dimension line carries // ESTIMATED

affects:
  - 02-02 (library submodules — references params.scad in toolchain docs)
  - 02-03 (room shell — `include <../params.scad>` is its first line)
  - Phase 3+ (all furniture/zone scad files use params.scad constants)
  - Phase 4 (BFOR-01 measurement replaces // ESTIMATED markers in params.scad)

tech-stack:
  added:
    - PyYAML 6.0.3 (already in .venv; used via yaml.safe_load in sync-colors.py)
    - pathlib + re + difflib + argparse (stdlib; no new installs)
  patterns:
    - Managed BEGIN/END marker block pattern for machine-generated code regions in hand-edited files
    - yaml.safe_load-only YAML deserialization (mirrors generate-labels.py; ASVS V5)
    - Standalone assertion script with failures[] accumulation + PASSED/FAILED exit-code contract (mirrors test_generate_labels.py)
    - --check mode: regenerate-in-memory and compare to file, exit 1 with unified diff on mismatch

key-files:
  created:
    - params.scad (root) — single source of truth; dims // ESTIMATED, SCALE=1/25, $fn=12, COLOR_* managed block
    - scripts/sync-colors.py — YAML→OpenSCAD codegen: populates and verifies the COLOR_* block
    - scripts/check-estimated.py — CI gate: every numeric UPPER_SNAKE dim must carry // ESTIMATED
  modified: []

key-decisions:
  - "params.scad is leaf-level (no include/use); all consuming .scad files load it with `include` (ADR-001); COLOR_* comes from sync-colors.py codegen not manual hex"
  - "Reserved inks (cobalt/indigo) emitted as commented-out on one line per RESEARCH Pattern 2 — present but blocked until Board assigns them (ADR-004)"
  - "check-estimated.py skips SCALE, $fn, and the GENERATED COLORS region; catches only hand-authored numeric dimension constants"

patterns-established:
  - "Pattern: BEGIN/END managed block — machine-generated region bounded by // ── BEGIN GENERATED COLORS ... // ── END GENERATED COLORS ──; splice replaces only that region, leaving hand-edited lines byte-identical"
  - "Pattern: --check verification mode — same generator function used for both write and verify; difflib.unified_diff shown on mismatch; forces COLOR_* to provably equal tokens.yaml"
  - "Pattern: standalone assertion script (no pytest) — failures[] accumulation, PASSED/FAILED report, sys.exit(0/1) exit contract"

requirements-completed: [CODE-02]

duration: 8min
completed: 2026-06-27
---

# Phase 02 Plan 01: Parametric Foundation — params.scad + Color Sync + Estimated Gate Summary

**Root `params.scad` leaf-level source of truth with 14 // ESTIMATED room dims, SCALE=1/25, and a machine-managed COLOR_* block provably equal to tokens.yaml via sync-colors.py --check.**

## Performance

- **Duration:** ~8 min
- **Started:** 2026-06-27T19:59:38Z
- **Completed:** 2026-06-27T20:07:58Z
- **Tasks:** 3
- **Files created:** 3

## Accomplishments

- Created `params.scad` at repo root: leaf-level (ADR-001 compliant), 14 dimension constants (ROOM_W/D/H, WALL_T, DOOR_*, WINDOW_*, OUTLET_*) each marked `// ESTIMATED`, `SCALE = 1/25` locked per ADR-002, `$fn = 12` dev default per ADR-001
- Created `scripts/sync-colors.py`: reads tokens.yaml via `yaml.safe_load` only, emits 11 active COLOR_* constants + 2 commented reserved inks into a BEGIN/END managed block; `--check` mode exits 0 when file matches tokens.yaml (T-02-02 mitigated)
- Created `scripts/check-estimated.py`: standalone assertion script (mirrors test_generate_labels.py); skips SCALE/$fn/GENERATED COLORS region; catches any numeric UPPER_SNAKE dim missing `// ESTIMATED`; exits 0 on 14 passing constants, exits 1 and names the constant on failure

## Task Commits

1. **Task 1: scripts/sync-colors.py** — `52d28e5` (feat)
2. **Task 2: params.scad + sync-colors.py fix** — `197123d` (feat)
3. **Task 3: scripts/check-estimated.py** — `128b594` (feat)

## Files Created/Modified

- `/params.scad` — leaf-level UPPER_SNAKE constants: 14 estimated dims, SCALE=1/25, $fn=12, machine-managed COLOR_* block at bottom
- `/scripts/sync-colors.py` — tokens.yaml → COLOR_* managed block generator; mirrors generate-labels.py security posture (yaml.safe_load, raise SystemExit hard-fail, --check mode with difflib diff)
- `/scripts/check-estimated.py` — standalone assertion gate; accumulates failures[], PASSED/FAILED contract, sys.exit(0/1)

## Decisions Made

- Reserved inks (cobalt/indigo) follow RESEARCH Pattern 2 exactly: both on one commented line (`// COLOR_COBALT = "…"; COLOR_INDIGO = "…";`) rather than separate lines — format matches the managed-block example and satisfies `grep -q '// COLOR_COBALT' params.scad`
- Fixed reserved-ink emission after initial output showed `// COLOR_COBALT = …; // COLOR_INDIGO = …;` (double `//` was confusing in OpenSCAD comment context) — corrected to single `//` prefix per RESEARCH.md

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed reserved-ink comment format**
- **Found during:** Task 2 (after running sync-colors.py the first time)
- **Issue:** `generate_block()` was joining `["// COLOR_COBALT = …;", "// COLOR_INDIGO = …;"]` with a space, producing `// COLOR_COBALT = "…"; // COLOR_INDIGO = "…";` — the second `//` appeared as text within the first comment, which is valid OpenSCAD but visually confusing and diverged from RESEARCH Pattern 2 shape
- **Fix:** Changed to build items without `//` prefix, then prepend a single `//` to the joined string: `"// " + " ".join(items)` → `// COLOR_COBALT = "#2f5da8"; COLOR_INDIGO = "#5b53b0";`
- **Files modified:** `scripts/sync-colors.py`
- **Verification:** `python3 scripts/sync-colors.py --check` exits 0; `grep -q '// COLOR_COBALT' params.scad` passes
- **Committed in:** `197123d` (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (Rule 1 - format bug)
**Impact on plan:** Necessary correctness fix — reserved-ink format now matches RESEARCH Pattern 2 exactly. No scope creep.

## Issues Encountered

None beyond the reserved-ink format auto-fix above.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness

- `params.scad` is ready for Plan 02-03 (room shell): `include <../params.scad>` gives shell.scad all dim constants and COLOR_* colors
- `python3 scripts/sync-colors.py --check` is ready to wire into `make sync-colors-check` (Plan 02-03 Makefile extension)
- `python3 scripts/check-estimated.py` is ready to wire into `make verify` (Plan 02-03)
- CODE-02 partial: leaf-level + ESTIMATED + COLOR_* gates all pass; the include-not-use propagation gate (`grep -q 'include <../params.scad>' models/shell.scad`) is asserted in Plan 02-03 once shell.scad exists
- No blockers for Plan 02-02 (submodules) or Plan 02-03 (room shell)

## Self-Check: PASSED

- FOUND: params.scad
- FOUND: scripts/sync-colors.py
- FOUND: scripts/check-estimated.py
- FOUND: commit 52d28e5 (Task 1)
- FOUND: commit 197123d (Task 2)
- FOUND: commit 128b594 (Task 3)

---
*Phase: 02-parametric-foundation-toolchain-room-shell-pipeline*
*Completed: 2026-06-27*
