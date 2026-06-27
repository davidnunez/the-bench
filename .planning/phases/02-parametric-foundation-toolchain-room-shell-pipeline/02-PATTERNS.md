# Phase 2: Parametric Foundation — Toolchain + Room Shell + Pipeline - Pattern Map

**Mapped:** 2026-06-27
**Files analyzed:** 8 new/modified deliverables (from RESEARCH "Wave 0 Gaps")
**Analogs found:** 6 / 8 (4 exact, 2 role/partial, 2 no-analog — greenfield `.scad` + submodules)

> Source of file list: `02-RESEARCH.md` "Wave 0 Gaps" (lines 491-499) cross-checked against
> "Phase Requirements → Test Map" (lines 468-484). Verified on disk this session:
> `models/`, `renders/`, and `.gitmodules` **do not exist yet** — they are net-new in this phase.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `scripts/sync-colors.py` (new) | utility (codegen) | transform (YAML→`.scad`) | `scripts/generate-labels.py` | exact |
| `scripts/check-estimated.py` (new) | test (assertion script) | batch / file-I/O (read+assert) | `scripts/test_generate_labels.py` | exact |
| `Makefile` (modify) | config (build orchestration) | request-response (targets) | `Makefile` `validate`/`labels`/`renders` targets | exact (self) |
| `README.md` (modify) | config (docs) | — | `README.md` "How It Works" + `CLAUDE.md` install block | exact (self) |
| `params.scad` (new, root) | config (data source-of-truth) | transform (managed COLOR_* block) | `design-system/tokens.yaml` (data SoT) + `generate-labels.py` generated-header convention | role/partial |
| `renders/` + `floor-plan.png` + `perspective.png` (new) | artifact dir (committed output) | file-I/O (build output) | `design-system/labels/` committed-SVG dir | role-match |
| `models/shell.scad` (new) | model (geometry source) | transform (params→geometry) | none (no `.scad` exists yet) | no analog — use ADR-003 + RESEARCH Pattern 1 |
| `.gitmodules` + `models/lib/BOSL2` + `models/lib/QuackWorks` (new) | config (dependency pinning) | — | none (no submodules yet) | no analog — use RESEARCH install commands |

---

## Pattern Assignments

### `scripts/sync-colors.py` (utility, transform: tokens.yaml → COLOR_* managed block)

**Analog:** `scripts/generate-labels.py` — the canonical "python reads `tokens.yaml` via `yaml.safe_load` and emits an artifact" pattern. Mirror its structure, security posture, and self-validation discipline exactly.

**Header + security docstring to mirror** (`scripts/generate-labels.py:1-12`):
```python
#!/usr/bin/env python3
"""
scripts/generate-labels.py
Reads design-system/tokens.yaml → writes design-system/labels/the-bench-labels.svg
...
Security: yaml.safe_load() only — the unsafe loader is forbidden (prevents
          arbitrary object instantiation from a crafted tokens.yaml, ASVS V5).
"""
```
Replicate this banner for `sync-colors.py`: "Reads design-system/tokens.yaml → rewrites the GENERATED COLORS block in params.scad". Keep the explicit `yaml.safe_load` security note (this is also gated by `check-estimated.py`/tests — see shared pattern).

**Imports + path constants to mirror** (`scripts/generate-labels.py:14-20`):
```python
import yaml
import pathlib
...
TOKENS_PATH = pathlib.Path("design-system/tokens.yaml")
OUTPUT_PATH = pathlib.Path("design-system/labels/the-bench-labels.svg")
```
For `sync-colors.py` use `TOKENS = pathlib.Path("design-system/tokens.yaml")` and `PARAMS = pathlib.Path("params.scad")` (RESEARCH "sync-colors.py core" lines 382-395 names them `TOKENS`/`PARAMS`/`BEGIN`/`END`). Note constants are **relative to repo-root CWD** — every script here assumes it is run from the repo root (Makefile invokes `$(PYTHON) $(GENERATOR)` from root).

**`yaml.safe_load` loader (the load-bearing security control)** (`scripts/generate-labels.py:75-78`):
```python
def load_tokens():
    """Load tokens using yaml.safe_load (never yaml.load)."""
    with open(TOKENS_PATH, encoding="utf-8") as f:
        return yaml.safe_load(f)
```
Copy verbatim (rename to `load()` per RESEARCH line 389, keep `encoding="utf-8"`, keep `safe_load`).

**Token-tree access pattern to mirror** (`scripts/generate-labels.py:167-172`):
```python
types = tokens["types"]
roles = tokens["roles"]
base  = tokens["base"]
aubergine = xesc(roles["structure"]["hex"])   # probe identity = The Bench
cream     = xesc(base["paper"]["hex"])
```
The exact `tokens.yaml` shapes `sync-colors.py` must read (verified `design-system/tokens.yaml`):
- `types.<name>.bg` — 8 type inks (lines 23-55): signal/probe/pulse/broadcast/module/cadence/component/schematic
- `base.{paper,ink,surface}.hex` — base tones (lines 58-67)
- `roles.{accent,structure}.hex` — named roles (lines 70-80)
- `reserved.{cobalt,indigo}.hex` + `.status: "unbound"` (lines 84-92) — emit as **commented-out** `COLOR_*` per ADR-004 (see Shared Patterns / Color Integrity).

**Managed-block target shape in `params.scad`** (RESEARCH Pattern 2, `02-RESEARCH.md:238-255`):
```openscad
// ── BEGIN GENERATED COLORS — from design-system/tokens.yaml. Do not edit by hand. ──
// Regenerate: make sync-colors
COLOR_PAPER     = "#f5efe2";   // base.paper  — background / cream (base tone, no type meaning)
COLOR_PROBE     = "#4a2a57";   // type: probe (aubergine)  — The Bench identity ink
...
// reserved/unbound — present but MUST NOT be used until the Board assigns them (ADR-004):
// COLOR_COBALT = "#2f5da8"; COLOR_INDIGO = "#5b53b0";
// ── END GENERATED COLORS ──
```
`sync-colors.py` rewrites **only** the region between `BEGIN`/`END` markers via regex splice, leaving hand-edited dimension lines untouched (RESEARCH lines 391-395). Precedent for the "managed block, do not edit by hand" convention already exists in `CLAUDE.md` (Developer Profile block).

**`main()` + write + entrypoint to mirror** (`scripts/generate-labels.py:235-245`):
```python
def main():
    tokens = load_tokens()
    svg = build_svg(tokens)
    OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT_PATH.write_text(svg, encoding="utf-8")
    assert_well_formed_xml(OUTPUT_PATH)
    print(f"Generated: {OUTPUT_PATH} (well-formed XML, no overflow)")

if __name__ == "__main__":
    main()
```
Mirror: load → splice → `PARAMS.write_text(..., encoding="utf-8")` → print confirmation → `if __name__ == "__main__": main()`.

**`--check` mode (NEW, no analog method — but mirror the structural-guard ethos):** `generate-labels.py` hard-fails the build on a structural defect via `raise SystemExit(...)` (`scripts/generate-labels.py:112-122, 219-232`). Apply the same ethos to `--check`: re-read `tokens.yaml`, assert each `COLOR_*` already in `params.scad` equals the freshly-generated value; on mismatch `raise SystemExit(1)` (or `sys.exit(1)`) with a diff message. This is the `make sync-colors-check` gate (RESEARCH Test Map line 476: `python3 scripts/sync-colors.py --check`).

---

### `scripts/check-estimated.py` (test, batch: read params.scad → assert `// ESTIMATED`)

**Analog:** `scripts/test_generate_labels.py` — the standalone-assertion-script pattern (no pytest; verified absent in `02-RESEARCH.md:451`). Run via `python3 scripts/check-estimated.py`.

**Imports + path constants to mirror** (`scripts/test_generate_labels.py:8-17`):
```python
import sys
import pathlib
...
GENERATOR = pathlib.Path("scripts/generate-labels.py")
OUTPUT    = pathlib.Path("design-system/labels/the-bench-labels.svg")
TOKENS    = pathlib.Path("design-system/tokens.yaml")
```
For `check-estimated.py`: `PARAMS = pathlib.Path("params.scad")`.

**Failures-list accumulation pattern to mirror** (`scripts/test_generate_labels.py:26-41`):
```python
def run_tests():
    failures = []
    if not GENERATOR.exists():
        failures.append(f"FAIL T1: {GENERATOR} does not exist")
    else:
        src = GENERATOR.read_text()
        if "yaml.safe_load" not in src:
            failures.append("FAIL T2: generator does not call yaml.safe_load()")
        if "yaml.load(" in src:
            failures.append("FAIL T3: generator calls yaml.load() — must use safe_load()")
```
This "read source text, grep for required/forbidden substrings, append to `failures`" loop is exactly the shape `check-estimated.py` needs: read `params.scad` line-by-line, and for each numeric dimension-assignment line that is **not** a `COLOR_*`, not `SCALE`, and not inside the GENERATED COLORS block, assert the line carries a trailing `// ESTIMATED` comment; append a `FAIL` string when it doesn't (RESEARCH Test Map line 475).

**Report + exit-code pattern to mirror exactly** (`scripts/test_generate_labels.py:116-127`):
```python
    if failures:
        print("FAILED:")
        for f in failures:
            print(f"  {f}")
        sys.exit(1)
    else:
        print(f"PASSED: {len(EIGHT_TYPES)+7} checks all green")
        sys.exit(0)

if __name__ == "__main__":
    run_tests()
```
Copy this print/`sys.exit(1|0)` contract verbatim — Make targets depend on the non-zero exit on failure.

**Note:** the same `test_generate_labels.py` structure is the template for any *new* `verify`-gate scripts the planner adds (e.g. the include-not-use grep gate, the composable-shell grep gate). Several of those are pure shell greps in RESEARCH Test Map (lines 474, 477-479, 484) and may live inline in the Makefile rather than as scripts — see next section.

---

### `Makefile` (modify — extend, do not rewrite)

**Analog:** the existing `Makefile` itself. Match the established variable + target + banner conventions; replace the `renders:` stub; add `sync-colors`, `sync-colors-check`, `verify`.

**Variable conventions already present to extend** (`Makefile:10-17`):
```makefile
PYTHON   := python3
OPENSCAD := openscad
TOKENS   := design-system/tokens.yaml
LABELS   := design-system/labels/the-bench-labels.svg
GENERATOR := scripts/generate-labels.py

.PHONY: validate labels renders clean help
```
Add (matching `:=` style): `OPENSCADPATH := $(PWD)/models/lib` + `export OPENSCADPATH`, `SHELL_SCAD := models/shell.scad`, `PARAMS := params.scad`, `SYNC_COLORS := scripts/sync-colors.py`, `RENDER_FLAGS := --render --backend Manifold --hardwarnings -D '$$fn=64'` (the `$$` escapes `$` for Make — RESEARCH line 358). Extend `.PHONY` with `sync-colors sync-colors-check verify`.

**Inline-python-assertion target pattern to mirror** (`Makefile:21-30`, the `validate` target):
```makefile
validate:
	@echo "── validate: tokens.yaml ────────────────────────────────────────────────"
	yamllint $(TOKENS)
	@$(PYTHON) -c "\
import yaml, sys; \
t = yaml.safe_load(open('$(TOKENS)')); \
n = len(t.get('types', {})); \
assert n == 8, f'Expected 8 type keys, found {n}: ...'; \
print('types: OK (8 types)')"
	@echo "── validate: PASSED ─────────────────────────────────────────────────────"
```
This `@$(PYTHON) -c "..."` inline-assertion idiom is exactly what the `renders` F6-facets gate uses (RESEARCH lines 366-368): pipe `--summary` JSON to a file, then `@$(PYTHON) -c "import json,sys; ... assert g.get('facets',0)>0 ...; print('F6 OK ...')"`.

**Banner + `test -s` guard target pattern to mirror** (`Makefile:34-39`, the `labels` target):
```makefile
labels:
	@echo "── labels: generating SVG from tokens.yaml ──────────────────────────────"
	$(PYTHON) $(GENERATOR)
	@test -s $(LABELS) || { echo "ERROR: $(LABELS) is empty or missing"; exit 1; }
	@$(PYTHON) -c "import xml.dom.minidom; xml.dom.minidom.parse('$(LABELS)'); ..."
	@echo "── labels: PASSED — $(LABELS) generated ─────────────────────────────────"
```
Mirror for `sync-colors` (run `$(PYTHON) $(SYNC_COLORS)`), and reuse the `@test -s renders/floor-plan.png || { echo ...; exit 1; }` guard for the render PNGs (RESEARCH Test Map line 481).

**The stub to REPLACE** (`Makefile:43-44`):
```makefile
renders:
	@echo "── renders: Phase 2+ target — not yet active ────────────────────────────"
```
Replace with the real target (RESEARCH "Makefile renders target" lines 353-379): `renders: renders/floor-plan.png renders/perspective.png`, per-PNG `openscad ... $(RENDER_FLAGS) --projection {o|p} --camera ... --autocenter --viewall --imgsize ...`, an order-only `| renders` prereq with a `renders:` mkdir rule, and the F6-facets `@$(PYTHON) -c` assertion. Keep `--summary geometry --summary-file -` on the floor-plan render to prove F6 (RESEARCH lines 326-336).

**`help` target to keep in sync** (`Makefile:52-59`): add one `@echo` line per new target, matching the existing two-space-indent description format.

---

### `params.scad` (new, repo root — data source-of-truth)

**Analog:** partial. Two precedents combine:
1. **`design-system/tokens.yaml`** is the existing "single structured data source of truth that other artifacts derive from" (provenance block at `design-system/tokens.yaml:10-17`; pinned-snapshot ethos). `params.scad` plays the same role for dimensions, with its `COLOR_*` block *derived from* `tokens.yaml`.
2. **`generate-labels.py`'s generated-file header** (`scripts/generate-labels.py:190-192`: `<!-- Generated by scripts/generate-labels.py from design-system/tokens.yaml -->`) is the "this region is machine-managed, do not hand-edit" convention to replicate in the GENERATED COLORS block (RESEARCH Pattern 2 marker comments).

**Rules this file MUST honor (ADRs — these are constraints, not analogs):**
- **ADR-001 leaf-level** (`decisions/ADR-001-openscad-include-vs-use.md:48`): "Keep `params.scad` leaf-level: it must not itself `include` any other file." Test gate: `! grep -qE '^\s*(include|use)\s*<' params.scad` (RESEARCH line 474).
- **ADR-001 naming** (`decisions/ADR-001-openscad-include-vs-use.md:47`): all names `UPPER_SNAKE_CASE` (so consumers' `lower_case` locals never shadow them). Hence `ROOM_W`, `WALL_T`, `DOOR_X`, `COLOR_PAPER`, etc.
- **ADR-001 `$fn`** (`decisions/ADR-001-openscad-include-vs-use.md:32`): default `$fn ≈ 12` in source; raised to `64` **only** via the Makefile `-D '$fn=64'` override, never edited into source.
- **ADR-002 scale** (`decisions/ADR-002-dollhouse-print-scale.md:30-33`): exactly `SCALE = 1/25;  // doll-house print scale` with the `printed = real_mm * SCALE` usage comment. `SCALE` is exempt from the `// ESTIMATED` requirement (it is locked, not estimated).
- **`// ESTIMATED` convention** (RESEARCH Test Map line 475): every dimension line (ROOM_W/D/H, WALL_T, DOOR_*, WINDOW_*, OUTLET_*) carries a trailing `// ESTIMATED` comment — enforced by `check-estimated.py`. Phase 4 (BFOR-01) replaces these with measured values.

**Content shape** (RESEARCH architecture diagram lines 147-149 + Pattern 2 lines 238-255): hand-edited `// ESTIMATED` dims at top, `SCALE`, `$fn` default, then the machine-managed `// ── BEGIN GENERATED COLORS … END ──` block at the bottom.

---

### `renders/` + `floor-plan.png` + `perspective.png` (new committed-artifact dir)

**Analog:** `design-system/labels/` — the existing precedent for "a directory of committed, build-generated artifacts that are regenerated by a `make` target, not hand-authored." `make labels` regenerates `design-system/labels/the-bench-labels.svg`; `make renders` regenerates `renders/*.png` the same way.

**Convention to replicate:** the artifact is committed *and* reproducible (README "How It Works" lines 54-62 frames every render as "a buildable, diff-able artifact"). `.gitignore` already anticipates this (`/Users/davidnunez/src/the-bench/.gitignore:11-13`: "committed renders go in renders/, generated STLs in models/"); only `*.off`/`*.amf` scratch exports are ignored — the PNGs are **committed**. The directory is created by the Makefile order-only prereq (`renders:` mkdir rule), not committed empty.

---

### `models/shell.scad` (new — geometry source)

**Analog:** NONE. No `.scad` file exists anywhere in the repo (verified: `models/` does not exist). Use the two authoritative pattern sources instead:

1. **RESEARCH Pattern 1** (`02-RESEARCH.md:198-231`) — the full composable-shell skeleton: `include <../params.scad>`, per-wall modules with `connector_female` stub, door/window via `difference()`, a single top-level `room()` assembly call (renders directly in Phase 2; ignored when `use`d by a Phase 3 zone file).
2. **ADR-003** (`decisions/ADR-003-modular-dollhouse-walls.md:26-38`) — the module signatures and the explicit anti-pattern:
```openscad
// Correct architecture (composable from day 1)
module floor_base() { ... }
module wall_north(connector_female=true) { ... }
module wall_south(connector_female=true) { ... }
module wall_east(connector_female=true) { ... }
module wall_west(connector_female=true) { ... }
// Incorrect architecture (monolithic — do not do this)
// module room_shell() { linear_extrude(...) polygon([...]); }
```

**Rules this file MUST honor:**
- **ADR-001 include** (`decisions/ADR-001-openscad-include-vs-use.md:20-24`): first line is `include <../params.scad>` — **never** `use` (variables would silently become `undef`). Gate: `grep -q 'include <../params.scad>' models/shell.scad` (RESEARCH line 477).
- **ADR-003 stub comment** (`decisions/ADR-003-modular-dollhouse-walls.md:55`): the `connector_female` placeholder must carry a `// PHASE-6-STUB` comment so it is not mistaken for real joinery. Gate: `grep -q 'connector_female'` AND `! grep -q 'linear_extrude'` (RESEARCH line 478).
- **ADR-003 no hardcoded dims** (`decisions/ADR-003-modular-dollhouse-walls.md:56`): walls reference `params.scad` constants × position; no literal dimensions in wall modules.
- **No BOSL2 in v1** (RESEARCH Assumption A3, line 425): plain `cube` + `difference()` only — the submodules are pinned for CODE-01, not consumed by the shell.
- Door + window cutouts present (`DOOR_*`/`WINDOW_*`); outlets as low-relief marks driven by `OUTLET_*` (RESEARCH Open Question 4, line 435).

---

### `.gitmodules` + `models/lib/BOSL2` + `models/lib/QuackWorks` (new — dependency pinning)

**Analog:** NONE (no submodules exist; `.gitmodules` absent — verified). Use the verified RESEARCH install commands directly:

**Submodule add + pin** (RESEARCH "Submodule add + pin" lines 397-404):
```bash
git submodule add https://github.com/BelfrySCAD/BOSL2.git models/lib/BOSL2
git -C models/lib/BOSL2 checkout v2.0.745
git submodule add https://github.com/AndyLevesque/QuackWorks.git models/lib/QuackWorks
git -C models/lib/QuackWorks checkout $(git -C models/lib/QuackWorks rev-parse origin/main)
git add .gitmodules models/lib && git commit -m "chore: pin BOSL2 v2.0.745 + QuackWorks"
```

**Rules / constraints:**
- Pin BOSL2 to tag **v2.0.745**; QuackWorks has no tags → pin to a specific **main HEAD SHA** (RESEARCH lines 105-111, 397-404). Supply-chain control: canonical orgs only (BelfrySCAD, AndyLevesque), pin exact tag/SHA (RESEARCH Security lines 513, 519-520).
- `OPENSCADPATH` must point at the **parent** `models/lib` (not at `models/lib/BOSL2`) so `use <BOSL2/std.scad>` resolves (RESEARCH anti-pattern line 265).
- QuackWorks carries a **NOASSERTION** license — RESEARCH recommends a `checkpoint:human-verify` before any v2 redistribution; for Phase 2 it is only pinned, no code consumed (RESEARCH lines 132, 136).
- Resolution smoke test (RESEARCH Test Map line 473): `OPENSCADPATH=models/lib openscad -o /tmp/p.png --render --hardwarnings <(echo 'use <BOSL2/std.scad> cuboid(1);')` exits 0.

---

### `README.md` (modify — setup docs)

**Analog:** the existing `README.md` itself + the install block in `CLAUDE.md`.

- **"How It Works" pipeline list** (`README.md:54-62`) already references `make renders` (Phase 2+) and `models/` / `params.scad` — flip these from "Phase 2+" future tense to active, and document the one-command reproducible setup: `git submodule update --init --recursive` + `brew install --cask openscad@snapshot` (RESEARCH Wave 0 Gap line 499; install block RESEARCH lines 97-116).
- **Repo tree** (`README.md:29-45`) — add `params.scad`, `models/shell.scad`, `models/lib/`, `renders/`, `scripts/sync-colors.py`.
- **Status table** (`README.md:70-78`) — flip Phase 2 row from "Not started".
- **Toolchain rule to preserve** (CLAUDE.md): `openscad@snapshot` ONLY, never the bare `openscad` cask (deprecated 2021.01). RESEARCH correction (lines 11, 416-417): the binary is already installed (2026.06.12) — document for reproducibility; the *remaining* CODE-01 work is docs + submodules + `OPENSCADPATH` wiring, not running an installer.

---

## Shared Patterns

### `yaml.safe_load` only (security — ASVS V5)
**Source:** `scripts/generate-labels.py:14, 75-78` (loader) + `scripts/test_generate_labels.py:35-41` (the gate that enforces it).
**Apply to:** `scripts/sync-colors.py` (and asserted by tests / `check-estimated`-style gates).
```python
import yaml
def load_tokens():
    with open(TOKENS_PATH, encoding="utf-8") as f:
        return yaml.safe_load(f)          # never yaml.load(
```
The forbidden-substring gate to replicate (`scripts/test_generate_labels.py:36-41`): assert `"yaml.safe_load" in src` and `"yaml.load(" not in src`.

### Standalone assertion scripts (no pytest)
**Source:** `scripts/test_generate_labels.py:26, 116-127`.
**Apply to:** `check-estimated.py` and every `verify`/`sync-colors-check` gate.
Pattern: accumulate `failures = []`, append `f"FAIL …"` strings, then `print("FAILED:"); sys.exit(1)` on any failure else `print("PASSED: …"); sys.exit(0)`. Run via `python3 scripts/<name>.py`. (pytest is verified absent — RESEARCH line 451.)

### Make target idioms
**Source:** `Makefile:10-15` (vars `:=`), `21-30` (`@$(PYTHON) -c "..."` inline assertion), `34-39` (`@echo` banner + `@test -s … || { echo ERROR; exit 1; }` guard).
**Apply to:** every new target (`renders`, `sync-colors`, `sync-colors-check`, `verify`). Banner format: `── <target>: <msg> ──…` (box-drawing dashes). Guards and assertions are `@`-prefixed (silent unless they fail).

### F6-not-F5 render correctness (the project's defining gate)
**Source:** RESEARCH Pitfall 1/3 + Code Examples (`02-RESEARCH.md:284-302, 326-368`).
**Apply to:** the `renders` target and any committed PNG.
Always `--render --backend Manifold --hardwarnings` (never `--preview`); prove F6 via `--summary geometry --summary-file -` → assert `geometry.facets > 0` (preview emits `geometry: null`). Never trust OpenSCAD's exit code — a missing submodule warns but exits 0. Use `--autocenter --viewall` so framing survives Phase 4 dim changes. Makefile gate: `! grep -q -- '--preview' Makefile && grep -q 'Manifold' Makefile` (RESEARCH line 484).

### Semantic color integrity (ADR-004)
**Source:** `decisions/ADR-004-semantic-color-integrity.md:20, 32, 55` + `design-system/tokens.yaml:84-92`.
**Apply to:** `sync-colors.py` (emit), `params.scad` (the COLOR_* block), `models/shell.scad` (usage).
- Type inks carry meaning — never decorative. The v1 shell uses **base tones only** (`COLOR_PAPER`/`COLOR_SURFACE`/`COLOR_INK`), never a type ink (ADR-004 line 20; RESEARCH shell example lines 222-228).
- `reserved` inks (cobalt/indigo) are **unbound** — emit as commented-out `COLOR_*` lines; they "MUST NOT be used until the Board assigns them" (ADR-004 line 55).
- Repo **reflects, never invents** colors (ADR-004 line 34): `params.scad` COLOR_* must equal `tokens.yaml` exactly — enforced by `sync-colors.py --check`.
- Direction matters (RESEARCH Pitfall 4, lines 304-308): `tokens.yaml → params.scad` codegen is **in-scope** (in-repo, downstream); only the `Board → tokens.yaml` sync is deferred to v2.

### include-not-use propagation (ADR-001)
**Source:** `decisions/ADR-001-openscad-include-vs-use.md:20-24, 47-48`.
**Apply to:** `params.scad` (leaf — includes nothing) and `models/shell.scad` (`include <../params.scad>`).
Repo-wide gate (RESEARCH line 477): `! grep -rnE 'use\s*<[^>]*params\.scad' .` — any `use <…params.scad>` is silently wrong.

---

## No Analog Found

Files with no close existing match — planner uses ADRs + RESEARCH patterns (not a codebase analog):

| File | Role | Data Flow | Reason | Use Instead |
|------|------|-----------|--------|-------------|
| `models/shell.scad` | model | transform | No `.scad` file exists anywhere in repo (greenfield CAD) | RESEARCH Pattern 1 (`02-RESEARCH.md:198-231`) + ADR-003 signatures (`ADR-003:26-38`) |
| `.gitmodules` + `models/lib/{BOSL2,QuackWorks}` | config | — | No git submodules configured yet | RESEARCH install/pin commands (`02-RESEARCH.md:397-404`) |
| `params.scad` (partial) | config | transform | No `.scad` precedent; only the *managed-block* convention and the *data-SoT* role have analogs | `tokens.yaml` (SoT role) + Pattern 2 marker-block (`02-RESEARCH.md:238-255`) + ADR-001/002/004 |

## Metadata

**Analog search scope:** repo root, `scripts/`, `design-system/`, `decisions/`, `Makefile`, `.gitignore`, `README.md`, `CLAUDE.md`. Confirmed absent: `models/`, `renders/`, `.gitmodules`, any `*.scad`.
**Files scanned (read in full):** `scripts/generate-labels.py`, `scripts/test_generate_labels.py`, `Makefile`, `design-system/tokens.yaml`, `README.md`, `.gitignore`, ADR-001/002/003/004, `02-RESEARCH.md`.
**Pattern extraction date:** 2026-06-27
