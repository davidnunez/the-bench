#!/usr/bin/env python3
"""
scripts/sync-colors.py
Reads design-system/tokens.yaml → rewrites the GENERATED COLORS block in params.scad

No-arg run: splices a freshly generated COLOR_* block between the BEGIN/END markers
in params.scad, leaving all hand-edited dimension lines byte-identical.

--check mode: regenerates the block in memory, compares to the existing block in
params.scad, prints a unified diff and exits 1 on mismatch, exits 0 when equal.

Security: yaml.safe_load() only — the unsafe loader is forbidden (prevents
          arbitrary object instantiation from a crafted tokens.yaml, ASVS V5).
"""

import sys
import argparse
import difflib
import re

import yaml
import pathlib

TOKENS = pathlib.Path("design-system/tokens.yaml")
PARAMS = pathlib.Path("params.scad")
BEGIN  = "// ── BEGIN GENERATED COLORS"
END    = "// ── END GENERATED COLORS ──"

# Compiled regex: matches the full managed block (BEGIN line → END line, inclusive).
# re.DOTALL makes '.' match newlines so '.*?' spans the block interior.
_BLOCK_RE = re.compile(
    re.escape(BEGIN) + r"[^\n]*\n"   # full BEGIN line (any suffix after our prefix)
    r".*?"                            # block interior (non-greedy)
    + re.escape(END) + r"[^\n]*\n?",  # END line + optional trailing newline
    re.DOTALL,
)

# WR-02: hex value validation — must be exactly #RRGGBB
_HEX_RE = re.compile(r"^#[0-9a-fA-F]{6}$")


def _hex(v: str) -> str:
    """Validate that v is a CSS hex color (#RRGGBB). Raises SystemExit on failure."""
    if not _HEX_RE.match(str(v)):
        raise SystemExit(f"ERROR: invalid hex value in tokens.yaml: {v!r} — expected #RRGGBB")
    return v


def load():
    """Load tokens using yaml.safe_load (never yaml.load)."""
    with open(TOKENS, encoding="utf-8") as f:
        return yaml.safe_load(f)   # safe_load only — never yaml.load (ASVS V5)


def generate_block(t):
    """Generate the full COLOR_* managed block including BEGIN/END markers.

    Emits:
    - 3 base-tone constants  (COLOR_PAPER, COLOR_INK, COLOR_SURFACE)
    - 8 type-ink constants   (COLOR_SIGNAL … COLOR_SCHEMATIC)
    - 2 reserved commented-out lines (COLOR_COBALT, COLOR_INDIGO) per ADR-004
    """
    base     = t["base"]
    types    = t["types"]
    reserved = t["reserved"]

    # ADR-004: base tones carry no type meaning — annotate explicitly
    base_roles = {
        "paper":   "background / cream (base tone, no type meaning)",
        "ink":     "structure / near-black (base tone, no type meaning)",
        "surface": "card background (base tone, no type meaning)",
    }

    # ADR-004: type inks carry Signal Path type meaning always — label inline
    type_notes = {
        "signal":    ("magenta",    " — USE ONLY for signal-typed content"),
        "probe":     ("aubergine",  " — The Bench identity ink"),
        "pulse":     ("soft coral", ""),
        "broadcast": ("persimmon",  ""),
        "module":    ("amber",      ""),
        "cadence":   ("brown",      ""),
        "component": ("teal",       ""),
        "schematic": ("green",      ""),
    }

    lines = []

    # Full BEGIN marker line (RESEARCH Pattern 2 exact shape)
    lines.append(
        "// ── BEGIN GENERATED COLORS"
        " — from design-system/tokens.yaml. Do not edit by hand. ──"
    )
    lines.append("// Regenerate: make sync-colors")

    # Base tones: COLOR_PAPER, COLOR_INK, COLOR_SURFACE
    for key in ("paper", "ink", "surface"):
        name    = f"COLOR_{key.upper()}"
        hex_val = _hex(base[key]["hex"])   # WR-02: validate before interpolating
        role    = base_roles[key]
        lines.append(f'{name:<16} = "{hex_val}";   // base.{key} — {role}')

    # Type inks: COLOR_SIGNAL … COLOR_SCHEMATIC (ordered as tokens.yaml)
    for type_name, data in types.items():
        name    = f"COLOR_{type_name.upper()}"
        hex_val = _hex(data["bg"])          # WR-02: validate before interpolating
        label, extra = type_notes.get(type_name, ("", ""))
        comment = f"type: {type_name}"
        if label:
            comment += f" ({label})"
        comment += extra
        lines.append(f'{name:<16} = "{hex_val}";   // {comment}')

    # Reserved / unbound — commented out until the Board assigns them (ADR-004)
    lines.append(
        "// reserved/unbound — present but MUST NOT be used"
        " until the Board assigns them (ADR-004):"
    )
    reserved_items = []
    for key, data in reserved.items():
        name    = f"COLOR_{key.upper()}"
        hex_val = _hex(data["hex"])         # WR-02: validate before interpolating
        reserved_items.append(f'{name} = "{hex_val}";')
    # Emit all reserved inks on one commented line (RESEARCH Pattern 2 shape):
    # // COLOR_COBALT = "#2f5da8"; COLOR_INDIGO = "#5b53b0";
    lines.append("// " + " ".join(reserved_items))

    # END marker
    lines.append(END)

    return "\n".join(lines) + "\n"


def splice(content, block):
    """Replace the managed COLOR_* block in params.scad content with block.

    WR-02: uses a callable replacement (lambda) so backslashes and group
    references inside `block` are never reinterpreted as a regex template.
    """
    new_content, count = _BLOCK_RE.subn(lambda _m: block, content)  # literal replacement
    if count == 0:
        raise SystemExit(
            f"ERROR: managed color block not found in {PARAMS}.\n"
            f"  Expected '{BEGIN}' ... '{END}' markers.\n"
            f"  Add an empty block to params.scad before running sync-colors."
        )
    return new_content


def extract(content):
    """Return the current managed block from params.scad content, or None."""
    m = _BLOCK_RE.search(content)
    return m.group(0) if m else None


def main():
    parser = argparse.ArgumentParser(
        description=(
            "Sync COLOR_* managed block in params.scad from tokens.yaml. "
            "No args: rewrites block in place. "
            "--check: verify block is current, exit 1 if not."
        )
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Verify block matches tokens.yaml (exit 1 on mismatch, 0 when equal).",
    )
    args = parser.parse_args()

    if not TOKENS.exists():
        raise SystemExit(f"ERROR: {TOKENS} not found")
    if not PARAMS.exists():
        raise SystemExit(f"ERROR: {PARAMS} not found")

    t     = load()
    block = generate_block(t)

    if args.check:
        content = PARAMS.read_text(encoding="utf-8")
        current = extract(content)
        if current is None:
            raise SystemExit(
                f"ERROR (--check): managed color block not found in {PARAMS}.\n"
                "Run 'python3 scripts/sync-colors.py' to create it."
            )
        if current != block:
            diff = difflib.unified_diff(
                current.splitlines(keepends=True),
                block.splitlines(keepends=True),
                fromfile=f"{PARAMS} (current)",
                tofile=f"{PARAMS} (expected from {TOKENS})",
            )
            print("FAILED: COLOR_* block is out of sync with tokens.yaml")
            sys.stdout.writelines(diff)
            sys.exit(1)
        print(f"PASSED: COLOR_* block in {PARAMS} matches {TOKENS}")
        sys.exit(0)
    else:
        content = PARAMS.read_text(encoding="utf-8")
        PARAMS.write_text(splice(content, block), encoding="utf-8")
        print(f"Generated: {PARAMS} (COLOR_* block updated from {TOKENS})")


if __name__ == "__main__":
    main()
