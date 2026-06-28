#!/usr/bin/env python3
"""
Test suite for params.scad — asserts ZERO // ESTIMATED markers remain in params.scad.

Validates that every numeric room dimension constant has been replaced with a
measured value (no // ESTIMATED marker). Run after transcribing measurements.
Run: python3 scripts/check-measured.py
"""
import sys
import pathlib
import re

PARAMS = pathlib.Path("params.scad")

# Matches a numeric UPPER_SNAKE constant assignment, e.g. "ROOM_W = 3600;"
# Capture group 1: the constant name.
_DIM_LINE_RE = re.compile(r"^([A-Z][A-Z0-9_]+)\s*=\s*\d")

# Prefixes of lines to skip: the SCALE line and the $fn line.
# SCALE is locked by ADR-002 (not estimated); $fn is a render knob, not a dim.
_SKIP_NAMES = {"SCALE"}
_SKIP_FN    = re.compile(r"^\$fn\s*=")


def run_checks():
    """Read params.scad and assert no dimension line carries // ESTIMATED."""
    failures = []

    if not PARAMS.exists():
        failures.append(f"FAIL: {PARAMS} does not exist")
        print("FAILED:")
        for f in failures:
            print(f"  {f}")
        sys.exit(1)

    lines = PARAMS.read_text(encoding="utf-8").splitlines()
    inside_generated = False
    dim_count = 0

    for lineno, raw in enumerate(lines, start=1):
        line = raw.strip()

        # ── Track GENERATED COLORS region ────────────────────────────────────
        if "── BEGIN GENERATED COLORS" in line:
            inside_generated = True
            continue
        if "── END GENERATED COLORS" in line:
            inside_generated = False
            continue
        if inside_generated:
            continue  # Skip all COLOR_* lines — generated, not estimated

        # ── Skip blank and comment-only lines ────────────────────────────────
        if not line or line.startswith("//"):
            continue

        # ── Skip the $fn line (render knob, not a dimension) ─────────────────
        if _SKIP_FN.match(line):
            continue

        # ── Check whether this is a numeric UPPER_SNAKE assignment ───────────
        m = _DIM_LINE_RE.match(line)
        if not m:
            continue  # Not a dimension assignment (e.g., string or expression)

        name = m.group(1)

        # ── Skip names that are explicitly exempt ─────────────────────────────
        if name in _SKIP_NAMES:
            continue  # SCALE is locked, not estimated (ADR-002)

        dim_count += 1

        # ── Assert the // ESTIMATED marker is absent (presence is failure) ────
        if "// ESTIMATED" in raw:
            failures.append(
                f"FAIL: {name} (line {lineno}) still has // ESTIMATED — replace with measured value"
            )

    # ── Report ────────────────────────────────────────────────────────────────
    if failures:
        print("FAILED:")
        for f in failures:
            print(f"  {f}")
        sys.exit(1)
    else:
        print(f"PASSED: {dim_count} dimensions confirmed measured (0 // ESTIMATED markers)")
        sys.exit(0)


if __name__ == "__main__":
    run_checks()
