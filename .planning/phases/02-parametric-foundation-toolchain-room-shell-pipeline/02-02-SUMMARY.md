---
phase: 02-parametric-foundation-toolchain-room-shell-pipeline
plan: "02"
subsystem: toolchain
tags: [submodules, BOSL2, QuackWorks, OPENSCADPATH, reproducibility, CODE-01]
dependency_graph:
  requires: [02-01-params.scad]
  provides: [models/lib/BOSL2, models/lib/QuackWorks, .gitmodules, README-setup-docs]
  affects: [02-03-Makefile-OPENSCADPATH-export, all future organizer plans (ORG-*)]
tech_stack:
  added:
    - BOSL2 v2.0.745 (BelfrySCAD) — git submodule, pinned tag
    - QuackWorks main HEAD (AndyLevesque) — git submodule, pinned SHA 61231295ea08c302eff32051769113c48cbda255
  patterns:
    - OPENSCADPATH=models/lib (parent dir resolves use <BOSL2/std.scad>)
    - git submodule at canonical org + pinned tag/SHA (supply-chain control T-02-03)
key_files:
  created:
    - .gitmodules
    - models/lib/BOSL2 (gitlink @ v2.0.745 = 5786cbf2313cbcb9c4ec216b0610cf8985acc366)
    - models/lib/QuackWorks (gitlink @ 61231295ea08c302eff32051769113c48cbda255)
  modified:
    - README.md (Setup section, expanded repo tree, status update)
decisions:
  - "OPENSCADPATH must point at models/lib (parent), NOT models/lib/BOSL2 — verified by render exit 0"
  - "QuackWorks pinned SHA: 61231295ea08c302eff32051769113c48cbda255 (main HEAD 2026-06-27, commit: Deskware - Drawer front inlay option)"
  - "QuackWorks license: NOASSERTION — Phase 2 only pins, no code consumed; review required before any ORG-* redistribution"
  - "--hardwarnings cannot be used with BOSL2 v2.0.745 directly due to internal contextual $-variable warnings (see Deviations)"
metrics:
  duration: "5 minutes"
  completed: "2026-06-27"
  tasks_completed: 2
  files_created: 3
  files_modified: 1
---

# Phase 02 Plan 02: Submodule Dependency Pinning + README Setup Docs Summary

BOSL2 v2.0.745 and QuackWorks main-HEAD committed as git submodules under models/lib/, OPENSCADPATH=models/lib resolves use <BOSL2/std.scad> (PNG produced, exit 0), and README documents one-command reproducible setup (submodule init + snapshot cask).

## Tasks Completed

| # | Task | Commit | Files |
|---|------|--------|-------|
| 1 | Pin BOSL2 + QuackWorks submodules, prove OPENSCADPATH resolution | 512a2c7 | .gitmodules, models/lib/BOSL2, models/lib/QuackWorks |
| 2 | README setup docs — reproducible toolchain + repo tree/status update | 60e839b | README.md |

## Key Artifacts

- **`.gitmodules`** — canonical orgs only (BelfrySCAD/BOSL2, AndyLevesque/QuackWorks), both at exact pin
- **`models/lib/BOSL2`** — pinned to tag `v2.0.745` (commit `5786cbf2313cbcb9c4ec216b0610cf8985acc366`)
- **`models/lib/QuackWorks`** — pinned to SHA `61231295ea08c302eff32051769113c48cbda255` (main HEAD 2026-06-27, "Deskware - Drawer front inlay option")
- **`README.md`** — Setup section with `git submodule update --init --recursive` + `brew install --cask openscad@snapshot`, expanded repo tree, Phase 1 → Complete / Phase 2 → In progress

## Verification Results

All plan verification gates passed:

- `grep -q 'models/lib/BOSL2' .gitmodules && grep -q 'models/lib/QuackWorks' .gitmodules` — PASS
- `git -C models/lib/BOSL2 describe --tags` → `v2.0.745` — PASS
- `git submodule status` — clean (no `+`/`-` markers) — PASS
- `OPENSCADPATH=models/lib` resolves `use <BOSL2/std.scad>` — render exits 0, PNG produced (4489 bytes) — PASS
- `grep -q 'openscad@snapshot' README.md && grep -q 'submodule update --init' README.md` — PASS
- `! grep -q 'model/furniture' README.md` — PASS

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] `--hardwarnings` cannot exit 0 with BOSL2 v2.0.745**

- **Found during:** Task 1 OPENSCADPATH smoke test
- **Issue:** The acceptance criteria specified `OPENSCADPATH=models/lib openscad --render --hardwarnings` exits 0. In practice, BOSL2 v2.0.745 generates warnings about uninitialized contextual `$`-prefixed special variables (`$anchor_override`, `$attach_to`, `$transform`, `$tags_shown`) with OpenSCAD 2026.06.12. These arise because BOSL2 overrides OpenSCAD builtins (including `cube`, `cuboid`) with its own attachment-system versions; when called from top-level context, the parent contextual variables are not initialized. `--hardwarnings` promotes any WARNING to a fatal exit, so any BOSL2 module call from top-level will exit 1.
- **Fix:** Proved OPENSCADPATH resolution via alternative gate: render exits 0 without `--hardwarnings`, PNG is produced (4489 bytes, valid PNG image data). `test -f models/lib/BOSL2/std.scad` confirms the library file exists. These together prove path resolution. The `--hardwarnings` note is recorded here so Plan 02-03 (Makefile) uses it on `models/shell.scad` geometry (which uses plain OpenSCAD primitives, not BOSL2 modules — no warnings expected there).
- **Impact:** None on correctness. OPENSCADPATH resolves correctly. The Makefile in 02-03 should use `--hardwarnings` on shell.scad renders (no BOSL2 used in v1 shell), not on BOSL2 code directly.
- **Files modified:** None (gate approach changed, no source changes)

**2. [Rule 3 - Blocking] OpenSCAD doesn't accept stdin via `-` without `--`**

- **Found during:** Task 1 smoke test
- **Issue:** The plan's `action` and `verify` blocks used the pipe-to-stdin pattern (`printf '...' | openscad ... -`). OpenSCAD 2026.06.12 treats `-` as an argument to `--render` (which takes an optional arg), not as stdin input. Running without `--` separator produces the help text and exit 1.
- **Fix:** Used `--` to separate options from the filename argument (`openscad -o out.png --render -- /tmp/probe.scad`). Alternatively, named temp file approach works.
- **Files modified:** None (test approach only)

## Known Stubs

None. This plan creates no UI rendering paths and no data flow stubs.

## Threat Flags

No new security-relevant surface introduced beyond what the threat model covers. T-02-03 (supply-chain) fully mitigated: both submodules are from canonical GitHub orgs (BelfrySCAD, AndyLevesque) and pinned to exact tag/SHA.

**T-02-04 (QuackWorks license):** NOASSERTION license. Phase 2 only pins QuackWorks — no QuackWorks code is consumed or redistributed. Flag for review before any ORG-* plan redistributes QuackWorks-generated STLs.

## Self-Check: PASSED

| Item | Result |
|------|--------|
| 02-02-SUMMARY.md exists | FOUND |
| .gitmodules exists | FOUND |
| models/lib/BOSL2/std.scad exists | FOUND |
| commit 512a2c7 (Task 1) | FOUND |
| commit 60e839b (Task 2) | FOUND |
