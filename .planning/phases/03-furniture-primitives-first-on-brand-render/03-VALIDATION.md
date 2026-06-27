---
phase: 3
slug: furniture-primitives-first-on-brand-render
status: approved
nyquist_compliant: true
wave_0_complete: true
created: 2026-06-27
---

# Phase 3 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.
> Source: 03-RESEARCH.md § Validation Architecture. No pytest — this project
> validates via GNU Make targets + standalone Python assertion scripts.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | GNU Make targets + standalone Python assertion scripts (pytest verified absent in Phase 2) |
| **Config file** | `Makefile` (repo root) |
| **Quick run command** | `make renders` (F6 renders with `facets>0` gate) |
| **Full suite command** | `make validate && make sync-colors-check && make verify && make renders` |
| **Estimated runtime** | ~20 seconds (Manifold F6 on composed model) |

---

## Sampling Rate

- **After every task commit:** Run `make verify` (fast file/grep assertions)
- **After every plan wave:** Run `make renders` (proves geometry composes + renders)
- **Before `/gsd:verify-work`:** `make validate && make sync-colors-check && make verify && make renders` all green
- **Max feedback latency:** ~20 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 3-W0 | 01 | 0 | CODE-04 | — | N/A | unit | `make verify` (furniture files + overview.scad exist) | ❌ W0 | ⬜ pending |
| 3-furn | 01 | 1 | CODE-04 | — | N/A | unit | `grep -q 'module standing_desk' models/furniture/desk.scad && grep -q 'module alex_unit' models/furniture/alex-unit.scad` | ❌ W0 | ⬜ pending |
| 3-incl | 01 | 1 | CODE-04 | — | N/A | unit | `grep -q 'include <../../params.scad>' models/furniture/desk.scad` (each furniture file) | ❌ W0 | ⬜ pending |
| 3-nocall | 01 | 1 | CODE-04 | — | N/A | unit | `! grep -qE '^[a-z_]+\(\)' models/furniture/desk.scad` (no bare top-level module call) | ❌ W0 | ⬜ pending |
| 3-est | 01 | 1 | CODE-04 | — | N/A | unit | `python3 scripts/check-estimated.py` (existing — auto-covers new constants) | ✅ | ⬜ pending |
| 3-color | 01 | 1 | DSGN-02 | — | N/A | unit | `grep -q 'COLOR_INK' models/furniture/desk.scad` (each furniture file; no literal hex) | ❌ W0 | ⬜ pending |
| 3-compose | 02 | 2 | CODE-04 | — | N/A | integration | `make renders` (`facets>0` gate proves furniture geometry composed in overview.scad) | ❌ W0 | ⬜ pending |
| 3-nonempty | 02 | 2 | DSGN-02 | — | N/A | integration | `make renders` + `facets>0` (furniture adds facets beyond Phase 2 baseline of 116) | ❌ W0 | ⬜ pending |
| 3-readme | 03 | 3 | SPINE-02 | — | N/A | unit | `grep -q '!\[' README.md && grep -q 'renders/floor-plan.png' README.md` | ❌ W0 | ⬜ pending |
| 3-committed | 03 | 3 | SPINE-02 | — | N/A | smoke | `test -s renders/floor-plan.png && test -s renders/perspective.png` | ✅ (Phase 2 PNGs; updated here) | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `models/furniture/desk.scad` — `standing_desk()` module (CODE-04)
- [ ] `models/furniture/alex-unit.scad` — `alex_unit()` module (CODE-04)
- [ ] `models/furniture/maker-bench.scad` — `maker_bench()` module (CODE-04)
- [ ] `models/furniture/shelving.scad` — `shelving_unit()` module (CODE-04)
- [ ] `models/overview.scad` — scene assembler: `room()` + all furniture (CODE-04)
- [ ] `params.scad` — furniture dimension constants with `// ESTIMATED` markers (CODE-04)
- [ ] `Makefile` — `OVERVIEW_SCAD` + `FURNITURE_SCAD` vars; render target sources updated; `verify` target extended (CODE-04, DSGN-02)
- [ ] `renders/floor-plan.png` + `renders/perspective.png` — re-rendered from overview.scad with furniture (DSGN-02)
- [ ] `README.md` — inline image embeds + status table update (SPINE-02)

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Brand palette reads as intended on furniture (contrast, "on-brand" feel) | DSGN-02 | Aesthetic judgment; `grep` proves `COLOR_*` usage but not visual quality | Open `renders/perspective.png`; confirm near-black furniture reads cleanly against cream walls/floor |
| Renders display inline on the GitHub repo page with zero build step | SPINE-02 | GitHub markdown rendering can't be asserted from CLI | View README on github.com; confirm both PNGs render inline with alt text |

---

## Validation Sign-Off

- [x] All tasks have automated verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 30s
- [x] `nyquist_compliant: true` set in frontmatter (confirmed by plan-checker)

**Approval:** approved 2026-06-27
