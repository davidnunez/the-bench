---
phase: 2
slug: parametric-foundation-toolchain-room-shell-pipeline
status: approved
nyquist_compliant: true
wave_0_complete: false
created: 2026-06-27
---

# Phase 2 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.
> Seeded from `02-RESEARCH.md` → **Validation Architecture**. This is a Make +
> shell + small-python project — there is **no pytest**. "Tests" are Make targets
> and standalone python/shell assertions; geometry checks are render-smoke gates
> using OpenSCAD's own `--summary geometry`.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | GNU Make targets + standalone python/shell assertion scripts (no pytest) |
| **Config file** | `Makefile` (root) |
| **Quick run command** | `make renders` (smoke: produces PNGs, asserts F6 via `--summary geometry`) |
| **Full suite command** | `make validate && python3 scripts/sync-colors.py --check && make verify && make renders` |
| **Estimated runtime** | ~2 s (Manifold render of this geometry is sub-second; verified ~0.05 s on a test box) |

---

## Sampling Rate

- **After every task commit:** Run `make renders` (fast under Manifold) + the F6 `geometry.facets>0` assertion.
- **After every plan wave:** Run `make validate && python3 scripts/sync-colors.py --check && make verify && make renders`.
- **Before `/gsd:verify-work`:** Full suite green + both PNGs committed + `git submodule status` clean.
- **Max feedback latency:** ~2 seconds.

---

## Per-Task Verification Map

> Task IDs (`02-NN-NN`) are assigned by the planner. The rows below are the
> requirement→gate bindings each task must satisfy; the planner maps each to its
> concrete task and wave. Commands are verified-to-behave per RESEARCH.md.

| Requirement | Behavior | Test Type | Automated Command | File Exists | Status |
|-------------|----------|-----------|-------------------|-------------|--------|
| CODE-01 | `openscad@snapshot` pinned version present | smoke | `openscad --version \| grep -q 2026.06.12` | ✅ binary present | ⬜ pending |
| CODE-01 | BOSL2 + QuackWorks submodules registered | unit | `grep -q 'models/lib/BOSL2' .gitmodules && grep -q 'models/lib/QuackWorks' .gitmodules` | ❌ W0 (`.gitmodules`) | ⬜ pending |
| CODE-01 | `OPENSCADPATH` resolves a lib | integration | render a one-liner `use <BOSL2/std.scad>` with `OPENSCADPATH=models/lib ... --render --hardwarnings` exit 0 | ❌ W0 (after submodule add) | ⬜ pending |
| CODE-02 | `params.scad` at root, leaf-level (no include/use) | unit | `test -f params.scad && ! grep -qE '^\s*(include\|use)\s*<' params.scad` | ❌ W0 | ⬜ pending |
| CODE-02 | every dimension marked `// ESTIMATED` | unit | `python3 scripts/check-estimated.py` | ❌ W0 | ⬜ pending |
| CODE-02 | `COLOR_*` equals `tokens.yaml` | unit | `python3 scripts/sync-colors.py --check` | ❌ W0 | ⬜ pending |
| CODE-02 | models `include` params.scad, never `use` it | unit | `! grep -rnE 'use\s*<[^>]*params\.scad' . && grep -q 'include <../params.scad>' models/shell.scad` | ❌ W0 | ⬜ pending |
| CODE-03 | shell is composable (not monolithic) | unit | `grep -qE 'module wall_(north\|south\|east\|west)' models/shell.scad && ! grep -q 'linear_extrude' models/shell.scad` | ❌ W0 | ⬜ pending |
| CODE-03 | door + window cutouts present | unit | `grep -qE 'DOOR_\|WINDOW_' models/shell.scad` | ❌ W0 | ⬜ pending |
| CODE-03 | shell renders to non-empty geometry | integration | render + assert `geometry.facets>0` | ❌ W0 | ⬜ pending |
| CODE-05 | `make renders` emits both PNGs | smoke | `make renders && test -s renders/floor-plan.png && test -s renders/perspective.png` | ❌ W0 | ⬜ pending |
| CODE-05 | PNGs valid + correctly sized | unit | `file renders/floor-plan.png \| grep -q 'PNG image data'` (+ `sips -g pixelWidth` matches imgsize) | ❌ W0 | ⬜ pending |
| CODE-05 | committed render is F6 not F5 | integration | `--summary geometry --summary-file -`; assert JSON `geometry.facets>0` (preview ⇒ `null`) | ❌ W0 | ⬜ pending |
| CODE-05 | Makefile uses `--render`/Manifold/`--hardwarnings`, never `--preview` | unit | `! grep -q -- '--preview' Makefile && grep -q -- '--render' Makefile && grep -q 'Manifold' Makefile` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `params.scad` (root) — dims `// ESTIMATED`, `SCALE=1/25`, `$fn` defaults, `COLOR_*` managed block (CODE-02)
- [ ] `.gitmodules` + `models/lib/BOSL2` (v2.0.745) + `models/lib/QuackWorks` (pinned `main` SHA) (CODE-01)
- [ ] `models/shell.scad` — composable shell (`wall_*` modules), door/window/outlet cutouts (CODE-03)
- [ ] `scripts/sync-colors.py` (+ `--check` mode) — tokens.yaml → `COLOR_*` managed block (CODE-02)
- [ ] `scripts/check-estimated.py` — assert every dimension carries `// ESTIMATED` (CODE-02)
- [ ] Makefile: real `renders:` target (replace stub) + `sync-colors` / `sync-colors-check` / `verify` (grep gates) targets (CODE-05)
- [ ] `renders/` directory (created by Makefile order-only prereq)
- [ ] Setup docs: `git submodule update --init --recursive` + `brew install --cask openscad@snapshot` in README/CONTRIBUTING (CODE-01 reproducibility)

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Camera framing reads well (top-down floor-plan + perspective are legible, not clipped) | CODE-05 | Aesthetic framing angles are `[ASSUMED]` in research — mechanics verified, composition needs a one-time human eyeball | Open `renders/floor-plan.png` and `renders/perspective.png`; confirm the full shell is in frame and the floor plan is readable |

---

## Validation Sign-Off

- [x] All tasks have an `<automated>` verify or a Wave 0 dependency
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 5s
- [x] `nyquist_compliant: true` set in frontmatter

> `wave_0_complete` stays `false` until execution builds the Wave 0 scripts
> (`sync-colors.py`, `check-estimated.py`); flip it during `/gsd:execute-phase`.

**Approval:** approved 2026-06-27 (plan-checker: plans content-compliant on all Nyquist gates 8a–8e)
