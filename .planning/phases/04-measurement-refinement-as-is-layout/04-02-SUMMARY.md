---
phase: 04-measurement-refinement-as-is-layout
plan: "02"
subsystem: measurement-infrastructure
tags: [gate-script, measurement, worksheet, python]
dependency_graph:
  requires: [04-01]
  provides: [check-measured.py, docs/measurement-worksheet.md]
  affects: [04-03]
tech_stack:
  added: []
  patterns: [inverted-gate-pattern, grouped-measurement-checklist]
key_files:
  created:
    - scripts/check-measured.py
    - docs/measurement-worksheet.md
  modified: []
decisions:
  - "check-measured.py inverts check-estimated.py: presence of // ESTIMATED is failure; 0 markers = pass"
  - "Worksheet groups A-J match physical measurement order (room -> door -> window -> closet -> vent -> outlet -> desk -> Alex -> maker -> shelf)"
metrics:
  duration: 5min
  completed_date: "2026-06-28"
  tasks_completed: 2
  files_created: 2
---

# Phase 04 Plan 02: Measurement Infrastructure Summary

Inverted ESTIMATED gate (`check-measured.py`) + grouped measurement worksheet (`docs/measurement-worksheet.md`) — the phase's failing end-to-end test (RED today, GREEN after 04-03 transcribes real values) plus the one-pass physical checklist David fills with a tape measure.

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | Create scripts/check-measured.py | b165dfe | scripts/check-measured.py |
| 2 | Generate docs/measurement-worksheet.md | ec285b3 | docs/measurement-worksheet.md |

## What Was Built

**scripts/check-measured.py** — Structural inversion of `check-estimated.py`. Scans `params.scad` for numeric UPPER_SNAKE assignments; fails (exit 1) when any `// ESTIMATED` marker is present, passes (exit 0) only when zero markers remain. Currently RED with 43 ESTIMATED markers — the intended pre-transcription state. The GENERATED COLORS region guard, `_DIM_LINE_RE`, `_SKIP_NAMES`, and `_SKIP_FN` are preserved verbatim from `check-estimated.py`; only the assertion polarity and messages are inverted.

**docs/measurement-worksheet.md** — Human-fillable checklist organized in Groups A–J matching physical measurement order. Each group is a markdown table with `| Param | Description | Measured Value |` columns and blank value cells. Covers all 43 ESTIMATED params including the CLOSET_* and VENT_* added by 04-01. Closes with 5 orientation cross-check checkboxes (door WEST, window EAST, vent SOUTH, Alex NORTH, closet SW) to reconcile against the room sketch before transcribing.

## Deviations from Plan

None — plan executed exactly as written. No Makefile changes made (verify target remains green during Wave 1, as required).

## Known Stubs

None. Both files are complete and functional.

## Threat Flags

None. Local Python gate reads a local file; no network, auth, or data persistence surface.

## Self-Check

- [x] scripts/check-measured.py exists and is executable
- [x] python3 check-measured.py exits 1 (RED) with 43 FAIL lines
- [x] python3 -c "import ast; ast.parse(...)" succeeds
- [x] grep -c "in raw" returns 1 (presence-is-failure assertion present)
- [x] docs/measurement-worksheet.md is non-empty
- [x] All 12 param tokens from verify loop present in worksheet
- [x] grep -c "Measured Value" returns 10 (one per group A–J)
- [x] 5 orientation cross-check checkboxes present
- [x] Commits b165dfe and ec285b3 exist

## Self-Check: PASSED
