---
phase: 02-parametric-foundation-toolchain-room-shell-pipeline
reviewed: 2026-06-27T20:51:22Z
depth: standard
files_reviewed: 7
files_reviewed_list:
  - params.scad
  - models/shell.scad
  - Makefile
  - scripts/sync-colors.py
  - scripts/check-estimated.py
  - README.md
  - .gitmodules
findings:
  critical: 0
  warning: 6
  info: 5
  total: 11
status: issues_found
---

# Phase 2: Code Review Report

**Reviewed:** 2026-06-27T20:51:22Z
**Depth:** standard
**Files Reviewed:** 7
**Status:** issues_found

## Summary

Phase 2 delivers a clean, well-commented parametric foundation: `params.scad` as a
single source of truth, a composable `shell.scad` (no BOSL2, plain `cube`+`difference`),
two Python guard scripts, and an F6/Manifold Makefile pipeline. The structure is sound
and the ADR conventions are followed faithfully. No security vulnerabilities or
crash-on-ship defects were found — the only injection surface (`sync-colors.py` writing
into a `.scad` file) is fed exclusively by a trusted, version-controlled `tokens.yaml`.

That said, the adversarial pass surfaced a real geometric correctness defect and several
robustness/quality gaps that undercut the project's own thesis (an honest, enforceable
"space as code" model):

- **A systematic vertical error**: walls and openings share the floor slab's z-frame, so
  every "above finished floor" height is off by `WALL_T` (150 mm), and the floor slab
  forms a lip across the doorway. (WR-01)
- **A latent corruption path** in `sync-colors.py`: the regenerated block is passed as a
  `re.sub` replacement *template*, where `\`/group-references are interpreted. (WR-02)
- **A dead guard**: `check-estimated.py` is invoked by no Makefile target and is
  undocumented in the README — the ESTIMATED invariant it enforces never actually runs.
  (WR-03)
- **Inconsistent F6 verification** between the two render targets. (WR-04)
- **Fragile error reporting** in the inline `validate` Python. (WR-05)
- **A predictable, non-portable, uncleaned `/tmp` summary file** in the render gate. (WR-06)

No source files were modified during review.

## Warnings

### WR-01: Floor slab and walls share a z-origin — all heights off by `WALL_T`, doorway blocked

**File:** `models/shell.scad:22-26, 32-52, 86-103`
**Issue:**
`floor_base()` occupies `z ∈ [0, WALL_T]` (cube `[ROOM_W, ROOM_D, WALL_T]`), while every
wall is `cube([..., ROOM_H])` starting at `z = 0`, and every opening is positioned in that
same frame. Because the slab and walls overlap from `z = 0` to `z = WALL_T`, the interior
floor surface is at `z = WALL_T` (150 mm), not `z = 0`. This breaks the documented
semantics of `params.scad`, where `ROOM_H`, `WINDOW_SILL`, `DOOR_H`, and `OUTLET_SILL_Z`
are all defined as "above finished floor":

- Ceiling clear height becomes `ROOM_H - WALL_T = 2250 mm`, not the stated 2400 mm.
- The window sill sits `WINDOW_SILL - WALL_T = 750 mm` above the floor, not 900 mm.
- The door opening is cut from `z = 0` to `DOOR_H`, but the floor slab fills `z ∈ [0, 150]`
  across the entire footprint — including the doorway — so the assembled/printed model has
  a 150 mm (6 mm at 1:25) lip across the door threshold and a clear opening of only
  ~1950 mm.

For a model whose entire premise is an honest, measurable, print-driven "space as code,"
this is a real correctness defect, not just cosmetics.
**Fix:** Drop the floor below the finished-floor datum so its top is `z = 0`, keeping
walls/openings measured from `z = 0`:
```scad
module floor_base() {
    // Slab sits BELOW finished floor (z=0); top face = finished floor.
    translate([0, 0, -WALL_T])
        cube([ROOM_W, ROOM_D, WALL_T]);
}
```
(Equivalently, lift the four walls by `WALL_T` in `room()`. Either way, the floor must not
share the `[0, WALL_T]` band with the walls.)

### WR-02: `sync-colors.py` passes a generated string as a `re.sub` replacement template (latent corruption / injection surface)

**File:** `scripts/sync-colors.py:123-132, 45-120`
**Issue:**
`splice()` does `new_content, count = _BLOCK_RE.subn(block, content)`. Python treats the
second argument as a *replacement template*: backslash escapes and group references
(`\1`, `\g<name>`, `\g<0>`) are interpreted, and an unrecognized escape raises `re.error`.
`block` is generated from `tokens.yaml` values (`hex`, `bg`) and inline comment text. The
current tokens contain no backslashes, so it works today — but any future token value (or
comment) containing a `\` would silently corrupt `params.scad` or crash the sync. This is
the exact "injection surface in sync-colors regeneration" risk: a trusted-but-unvalidated
token flows straight into a generated code file.

Compounding this, none of the spliced values are validated — `generate_block()` interpolates
`hex_val` directly into `COLOR_X = "{hex_val}";`. A token value containing a `"` would break
out of the OpenSCAD string literal and inject code into `params.scad`.
**Fix:** Use a function replacement (no template processing) and validate hex values:
```python
import re
_HEX_RE = re.compile(r"^#[0-9a-fA-F]{6}$")

def _hex(v):
    if not _HEX_RE.match(str(v)):
        raise SystemExit(f"ERROR: invalid hex value in tokens.yaml: {v!r}")
    return v

# ...use _hex(base[key]["hex"]) / _hex(data["bg"]) when building lines...

def splice(content, block):
    new_content, count = _BLOCK_RE.subn(lambda _m: block, content)  # function = literal
    if count == 0:
        raise SystemExit(f"ERROR: managed color block not found in {PARAMS}. ...")
    return new_content
```

### WR-03: `check-estimated.py` is never invoked — the ESTIMATED invariant is unenforced

**File:** `scripts/check-estimated.py:1-91`, `Makefile:33-117`
**Issue:**
`check-estimated.py` is described as the test suite that "asserts every dimension carries a
`// ESTIMATED` marker" so "no numeric room dimension constant drifts past Phase 4 unmarked."
But no Makefile target runs it — `validate`, `verify`, `renders`, and the rest never call it
(confirmed: `grep check-estimated Makefile` → no match). It is also absent from the README
"What's in the Repo" tree (which lists only `sync-colors.py` and `generate-labels.py`). The
guard therefore never executes in any local or CI flow, so the invariant it exists to protect
is effectively unprotected.
**Fix:** Wire it into `verify` (and document it in the README script list):
```make
verify:
	@echo "── verify: ESTIMATED-marker gate ────────────────────────────────────────"
	@$(PYTHON) scripts/check-estimated.py
	@echo "── verify: include-not-use gate (ADR-001) ───────────────────────────────"
	@! grep -rnl --include='*.scad' -E 'use\s*<[^>]*params\.scad' . | grep -v 'models/lib' | grep -q .
	# ...existing gates...
```

### WR-04: Perspective render lacks the F6/geometry assertion that floor-plan has

**File:** `Makefile:83-89` (vs `66-79`)
**Issue:**
The floor-plan target writes `--summary geometry` to a JSON file and asserts `facets > 0`,
explicitly to catch a fast-preview / missing-submodule empty render. The perspective target
performs no such check — it relies solely on `--render`/`Manifold` flags and a `test -s $@`
file-non-empty check. A degenerate or empty-geometry render still produces a small but
non-empty PNG, which passes `test -s`. The two render artifacts thus have unequal F6
guarantees, despite the comment on line 82 asserting the perspective is "Proven F6."
**Fix:** Apply the same summary+facets gate to the perspective target (ideally factor the
check into a shared recipe/script so both renders are verified identically):
```make
renders/perspective.png: $(SHELL_SCAD) $(PARAMS)
	@mkdir -p renders
	$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection p \
	  --camera 0,0,0,55,0,25,12000 --autocenter --viewall --imgsize 1600,1200 \
	  --summary geometry --summary-file /tmp/scad-perspective-summary.json $(SHELL_SCAD)
	@$(PYTHON) -c "import json; d=json.load(open('/tmp/scad-perspective-summary.json')); \
	g=d.get('geometry'); assert g and g.get('facets',0)>0, 'NOT an F6 render'; \
	print('F6 OK: facets=%d' % g['facets'])"
	@test -s $@ || { echo "ERROR: $@ is empty or missing"; exit 1; }
```

### WR-05: `validate` Python emits a confusing traceback instead of its assertion message on malformed tokens

**File:** `Makefile:40-45`
**Issue:**
```python
n = len(t.get('types', {}));
assert n == 8, f'Expected 8 type keys, found {n}: {list(t["types"].keys())}';
```
Two failure modes never surface the intended message:
1. If the `types:` key is missing, `n = 0`, the assertion fails, and evaluating the
   message f-string hits `t["types"]` → `KeyError` (raised *instead of* `AssertionError`),
   hiding the "Expected 8 type keys" diagnostic.
2. If `tokens.yaml` is empty, `yaml.safe_load` returns `None`, so `t.get('types', {})`
   raises `AttributeError: 'NoneType' object has no attribute 'get'` before the assert.
The schema-guard then fails with an opaque traceback rather than a clear validation error.
**Fix:** Validate `t` first and build the message from the already-safe value:
```python
assert isinstance(t, dict), 'tokens.yaml is empty or not a mapping'
types = t.get('types') or {}
assert len(types) == 8, f'Expected 8 type keys, found {len(types)}: {list(types.keys())}'
```

### WR-06: Render gate writes to a predictable, non-portable `/tmp` file that `clean` never removes

**File:** `Makefile:71-77, 119-122`
**Issue:**
The F6 gate hardcodes `/tmp/scad-floor-plan-summary.json` for both the OpenSCAD
`--summary-file` write and the Python read. This is a fixed, world-predictable path:
on a shared host it is a minor symlink/pre-creation foothold, parallel/`-j` or concurrent
runs collide on the same file, and the path is not portable (assumes a writable `/tmp`,
ignores `$TMPDIR`). It is also never deleted — `clean` only removes `$(LABELS)`, leaving
the stale summary behind.
**Fix:** Use a per-target file under a repo/`$TMPDIR`-scoped location (or `mktemp`) and
clean it:
```make
SUMMARY_DIR := $(CURDIR)/.build
# ...
	$(OPENSCAD) ... --summary-file $(SUMMARY_DIR)/floor-plan-summary.json $(SHELL_SCAD)
	@$(PYTHON) -c "import json; d=json.load(open('$(SUMMARY_DIR)/floor-plan-summary.json')); ..."
# clean:
	@rm -rf $(SUMMARY_DIR)
```

## Info

### IN-01: `connector_female` parameter is unused in all four wall modules

**File:** `models/shell.scad:32, 45, 58, 66`
**Issue:** Every wall module declares `connector_female = true` but never reads it, and all
call sites (`wall_south()`, `wall_north()`, etc.) invoke them with no arguments — so the
parameter is currently dead. This is documented as a `PHASE-6-STUB`, so it is intentional,
but worth tracking so it does not linger unused past Phase 6.
**Fix:** Acceptable as a documented stub; either consume it in Phase 6 or remove until then.

### IN-02: Scripts assume the current working directory is the repo root

**File:** `scripts/sync-colors.py:24-25`, `scripts/check-estimated.py:12`
**Issue:** Both scripts use cwd-relative paths (`pathlib.Path("design-system/tokens.yaml")`,
`pathlib.Path("params.scad")`). They work via `make` (run from the repo root) but fail with
a "not found" error if invoked from any other directory. The failure is clean, but the
coupling is fragile.
**Fix:** Anchor paths to the script location, e.g.
`ROOT = pathlib.Path(__file__).resolve().parent.parent` and build paths from `ROOT`.

### IN-03: Prefer make-intrinsic `$(CURDIR)` over `$(PWD)` for `OPENSCADPATH`

**File:** `Makefile:21`
**Issue:** `OPENSCADPATH := $(PWD)/models/lib` depends on the `PWD` environment variable
being present, exported, and current. `$(CURDIR)` is set intrinsically by Make and is
always correct regardless of how Make was invoked (e.g., `make -C`). Works on the target
platform today, but `$(CURDIR)` is the portable choice.
**Fix:** `OPENSCADPATH := $(CURDIR)/models/lib`

### IN-04: README shows `OPENSCADPATH=models/lib` (relative) while the Makefile sets it absolute

**File:** `README.md:53`
**Issue:** The README states libraries are "resolvable via `OPENSCADPATH=models/lib`," but
the Makefile exports an absolute `$(PWD)/models/lib`. Minor doc drift that could mislead a
reader resolving libraries manually outside `make`.
**Fix:** Align the README example with the Makefile (absolute / `$(CURDIR)`-anchored).

### IN-05: ESTIMATED check silently skips dimensions assigned via expressions

**File:** `scripts/check-estimated.py:16, 61-63`
**Issue:** `_DIM_LINE_RE = r"^([A-Z][A-Z0-9_]+)\s*=\s*\d"` requires the value to begin with a
digit. A future derived dimension such as `DESK_BACK = ROOM_D - 600;` (or any value starting
with a letter/paren/minus) would not match and would be treated as "not a dimension," so it
could drift unmarked past Phase 4 without tripping the guard. Fine for the current all-literal
params, but a blind spot as the model grows.
**Fix:** Broaden the value side of the regex (e.g. accept any non-comment RHS) or maintain an
explicit allowlist of non-dimension constants, rather than keying off a leading digit.

---

_Reviewed: 2026-06-27T20:51:22Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
