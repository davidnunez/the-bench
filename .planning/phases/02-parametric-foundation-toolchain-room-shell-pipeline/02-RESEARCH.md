# Phase 2: Parametric Foundation — Toolchain + Room Shell + Pipeline - Research

**Researched:** 2026-06-27
**Domain:** OpenSCAD scriptable CAD — toolchain pinning, headless render pipeline (Makefile), parametric room-shell geometry
**Confidence:** HIGH (every load-bearing CLI fact verified against the installed `openscad` 2026.06.12 binary; every library version verified against the live GitHub API)

## Summary

This phase stands up the OpenSCAD "space as code" pipeline end-to-end: a pinned, reproducible toolchain → a root `params.scad` single-source-of-truth (estimated dims + `COLOR_*` from `tokens.yaml`) → a composable room shell → a one-command `make renders` that commits true F6/Manifold PNGs with zero GUI steps. The four success criteria map cleanly onto CODE-01 (toolchain), CODE-02 (`params.scad`), CODE-03 (room shell), CODE-05 (render pipeline).

**Critical environment correction (verified, contradicts the brief):** OpenSCAD is **already installed** on this machine — `openscad@snapshot` **2026.06.12** is present (`/opt/homebrew/bin/openscad` → `/Applications/OpenSCAD.app`), and the bare 2021.01 cask is **not** present. The brief's premise "OpenSCAD is NOT yet installed" is stale. This does not eliminate CODE-01 work: the *binary* exists on this one machine, but the **documented one-command setup** (so anyone cloning the public repo reproduces it), the **BOSL2 + QuackWorks submodules** (not yet added — no `.gitmodules`, no `models/` dir), and the **`OPENSCADPATH` wiring** are all still to be built. Plan CODE-01 around documentation + submodules + path-wiring, not around running the installer.

**Highest-value verified findings:** (1) In this snapshot **Manifold is the default backend** and `--render` (no arg) forces full F6 geometry evaluation; `--preview` is the F5/ThrownTogether path. (2) `--summary geometry --summary-file -` is a *reliable, automatable F6-vs-F5 gate*: a true `--render` emits `{"geometry":{...,"facets":N,...}}`, whereas `--preview` emits `geometry: null`. (3) A **missing library/submodule does NOT fail the build** — it emits a `WARNING` but exits `0` and renders empty geometry; validation must use `--hardwarnings` and/or assert `facets>0`, never trust the exit code. (4) `-D '$fn=64'` raises facet resolution from the command line, satisfying ADR-001's "raise `$fn` only for committed artifacts via a Makefile override" with no source edits.

**Primary recommendation:** Build the thinnest vertical slice — pin both submodules under `models/lib/`, generate `COLOR_*` into a managed block in root `params.scad` from `tokens.yaml` (reusing the existing `generate-labels.py` `yaml.safe_load` pattern), write `models/shell.scad` as composable wall modules (ADR-003) coloured with **base tones only** (ADR-004), and extend the Makefile `renders:` target to emit `renders/floor-plan.png` + `renders/perspective.png` via `openscad --render --backend Manifold --hardwarnings -D '$fn=64'` with a `--summary` facets>0 gate. The room shell needs **no BOSL2/QuackWorks code** in v1 — plain `cube`/`difference()` primitives suffice; the submodules are pinned to satisfy CODE-01's reproducible-toolchain requirement, not because the shell consumes them yet.

<user_constraints>
## User Constraints

> No `CONTEXT.md` exists for Phase 2 (no `/gsd:discuss-phase` was run). The constraints below are the authoritative locked decisions sourced from CLAUDE.md, the Phase 1 ADRs, and the phase brief. Treat them with the same authority as locked decisions.

### Locked Decisions (from ADRs + CLAUDE.md)
- **ADR-001 — `include`, never `use`, for `params.scad`.** Every consuming `.scad` file begins with `include <…/params.scad>`. `use <params.scad>` is silently wrong (variables resolve to `undef`). Module files (furniture/zones) are loaded with `use`. `$fn ≈ 12` in dev, raised to `64` only for committed artifacts and only at top level (never inside modules).
- **ADR-002 — Print scale locked at 1:25.** `params.scad` defines `SCALE = 1/25;`. The room shell must be scale-aware (all geometry derives from real-mm dims × `SCALE` where physical output is concerned). Room target ~3.6 m × 4.2 m (estimated).
- **ADR-003 — Composable shell from day one.** `shell.scad` MUST be `floor_base()` + individual `wall_north/south/east/west()` modules with a `connector_female` placeholder parameter (`// PHASE-6-STUB`). A monolithic `linear_extrude(polygon([...]))` room is explicitly forbidden — it would force a Phase 6 rewrite.
- **ADR-004 — Semantic colour integrity.** Brand inks carry Signal Path type meaning and are never used decoratively. `tokens.yaml` is the pinned snapshot source of truth; the repo reflects, never invents, colours. **Mode colours are NOT type colours** (deferred to Phase 5). The Bench's identity ink is aubergine `#4a2a57` on cream `#f5efe2`.
- **Toolchain (CLAUDE.md):** `brew install --cask openscad@snapshot` ONLY — never the bare `openscad` cask (deprecated 2021.01, disabled 2026-09-01, incompatible with QuackWorks). BOSL2 + QuackWorks pinned as git submodules under `models/lib/`; resolved via `OPENSCADPATH`. `make` drives the pipeline; renders are committed PNGs.
- **F6, never F5, for committed artifacts** (success criterion 4 + ADR alignment). Manifold backend.
- **`params.scad` lives at repo ROOT** (success criterion 2) and is **leaf-level** — it `include`s nothing (ADR-001 consequence).

### Claude's Discretion (research recommends)
- Exact `COLOR_*` wiring mechanism (generated managed block vs. manual mirror + validation) — recommended below.
- Project directory layout under `models/` — recommended below.
- Exact camera/projection parameters — recommended below (mechanics verified; framing is a one-time tuning step).
- Whether the room shell uses BOSL2 in v1 — recommended: **no** (plain primitives).

### Deferred Ideas (OUT OF SCOPE for Phase 2)
- Furniture & zone primitives (CODE-04 → Phase 3).
- On-brand render styling / brand-palette-applied renders (DSGN-02 → Phase 3) — Phase 2 only needs *valid* PNGs.
- Real measurements (BFOR-01 → Phase 4) — Phase 2 dims stay `// ESTIMATED`.
- Mode annotations + equipment manifest (Phase 5).
- STL export, doll-house print, joint/connector geometry (Phase 6) — the `connector_female` stub is a placeholder only.
- `make sync-tokens` (Board→`tokens.yaml` upstream automation) — ADR-004 defers this to v2. (Note: `tokens.yaml`→`params.scad` `COLOR_*` generation is a *different, in-repo* direction and is NOT deferred — see Pitfall 4.)
- Any actual `use <BOSL2/...>` or `use <QuackWorks/...>` in model code (organizers are v2 / ORG-*).
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CODE-01 | OpenSCAD toolchain installed and pinned — `openscad@snapshot` + BOSL2 + QuackWorks submodule — reproducible via documented one-command setup | Binary verified present (2026.06.12). Submodule add/pin mechanics + `OPENSCADPATH` wiring verified (Standard Stack, Code Examples). BOSL2 v2.0.745 / QuackWorks `main` versions verified via GitHub API. |
| CODE-02 | `params.scad` single source of truth for room dims, estimated values, `include` not `use` | Structure + `COLOR_*` sync approach (Architecture Patterns, Pitfall 4). `// ESTIMATED` convention + leaf-level rule (ADR-001). Validation gates for include-not-use (Validation Architecture). |
| CODE-03 | Parametric room shell (walls, door, window, outlets) modeled from `params.scad` | Composable module architecture (ADR-003), plain-primitive approach (Don't Hand-Roll), code example (Code Examples). Plain `cube`/`difference()` — no BOSL2 needed for v1. |
| CODE-05 | One-command render pipeline (Makefile) produces committed top-down + perspective PNGs via F6 (Manifold) | Verified CLI invocations, F6 enforcement via `--summary geometry`, `--hardwarnings` trap-avoidance, `-D '$fn=64'` override, deps via `-d` (Code Examples, Validation Architecture). |
</phase_requirements>

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Toolchain install / pinning | Local dev environment (Homebrew cask) | Git (submodules) | Reproducibility is a documentation + version-pin concern, not runtime |
| Dimension/colour source of truth | `params.scad` (data file) | `tokens.yaml` (colour upstream) | ADR-001/004: one data file all models `include` |
| Library resolution | Build env (`OPENSCADPATH`) | Makefile | Path wiring belongs in the build orchestration layer |
| Geometry generation | `models/shell.scad` (OpenSCAD source) | — | Composable modules per ADR-003 |
| Render orchestration | Makefile (`make renders`) | OpenSCAD CLI | One-command pipeline; CLI does the headless work |
| Render-correctness enforcement (F6) | Makefile + `--summary`/`--hardwarnings` | Validation script | The pipeline must *prove* F6, not assume it |
| Colour→`.scad` sync | `scripts/sync-colors.py` (build step) | Makefile target | In-repo codegen, mirrors `generate-labels.py` |

## Standard Stack

### Core
| Library / Tool | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| OpenSCAD (snapshot cask) | **2026.06.12** (verified installed) | Modeling engine, headless render, STL export | Only scriptable plain-text solid modeler; `.scad` is git-diffable (the project's entire premise). Snapshot required for Manifold + QuackWorks. `[VERIFIED: openscad --version on this machine]` |
| BOSL2 | **v2.0.745** (published 2026-06-21) | Advanced shape library; **dependency of QuackWorks** | Required by QuackWorks; provides attachments/rounding for later phases. License BSD-2-Clause. **Not consumed by the v1 room shell.** `[VERIFIED: GitHub API api.github.com/repos/BelfrySCAD/BOSL2/releases/latest]` |
| QuackWorks | branch `main` (HEAD ~2026-02-04) | Underware/openGrid/Neogrid/Deskware/Multiconnect (organizers) | CODE-01 lists it; needed for v2/ORG-*. No tags — pin to a specific commit SHA. License NOASSERTION (custom — review before redistribution). **Not consumed by the v1 room shell.** `[VERIFIED: GitHub API api.github.com/repos/AndyLevesque/QuackWorks]` |
| GNU Make | system | Build/render pipeline | Already the project's build entry point (`Makefile` exists with `validate`/`labels`). `[VERIFIED: Makefile present]` |
| Homebrew cask `openscad@snapshot` | 2026.06.12 | One-command reproducible install | Official cask; analytics show active maintenance. `[VERIFIED: brew info --cask openscad@snapshot]` |

### Supporting
| Tool | Version | Purpose | When to Use |
|------|---------|---------|-------------|
| python3 + PyYAML | 3.14.6 / PyYAML **6.0.3** (in `.venv`) | Read `tokens.yaml` → emit `COLOR_*` | Build-time codegen step (`sync-colors.py`), mirrors `generate-labels.py`. `[VERIFIED: .venv/bin/python -c import yaml]` |
| `sips` | macOS native (`/usr/bin/sips`) | PNG dimension/validity check in validation | No ImageMagick `identify` present; `sips -g pixelWidth -g pixelHeight` works. `[VERIFIED: command -v sips]` |
| yamllint | 1.38.0 | Lint `tokens.yaml` (existing `validate` target) | Already wired. `[VERIFIED: yamllint --version]` |
| check-jsonschema | 0.37.3 (`.venv/bin`) | Manifest schema (Phase 5, not this phase) | Present but not needed in Phase 2. `[VERIFIED: .venv/bin/check-jsonschema --version]` |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Plain `cube`/`difference()` shell | BOSL2 `cuboid`/`prismoid`/attachments | BOSL2 adds rounding/attachment power but a hard dependency + slower first render; **unnecessary for a bare v1 shell**. Defer to when furniture geometry needs it. |
| Generated `COLOR_*` managed block | Manual mirror of hex + a validation assertion | Manual is thinner but drift-prone; generated guarantees `params.scad` == `tokens.yaml`. Both satisfy SC-2; generated recommended (see Pitfall 4). |
| `make` driving CLI | OpenSCAD GUI export | GUI export cannot be committed reproducibly and violates SC-3 ("no manual GUI step"). |
| ASCII STL (default) | `--export-format binstl` | Irrelevant to Phase 2 (STL is Phase 6); noted so Phase 6 picks binary. |

**Installation (the documented one-command setup for CODE-01):**
```bash
# 1. Toolchain (already satisfied on this machine — document for reproducibility)
brew install --cask openscad@snapshot           # 2026.06.12; NEVER the bare `openscad` cask
# Manifold is the DEFAULT backend in this snapshot — no GUI toggle required for CLI renders.
# (GUI users: Preferences > Advanced > Backend: Manifold.)

# 2. Pin libraries as submodules under models/lib/
git submodule add https://github.com/BelfrySCAD/BOSL2.git        models/lib/BOSL2
git -C models/lib/BOSL2 checkout v2.0.745                         # pin to verified tag
git submodule add https://github.com/AndyLevesque/QuackWorks.git models/lib/QuackWorks
# QuackWorks has no release tags — pin to current main HEAD commit:
git -C models/lib/QuackWorks checkout <HEAD-SHA-of-main>
git add .gitmodules models/lib/BOSL2 models/lib/QuackWorks
git commit -m "chore: pin BOSL2 + QuackWorks submodules"

# 3. Verify resolution (OPENSCADPATH points at the PARENT of BOSL2/, QuackWorks/)
export OPENSCADPATH="$PWD/models/lib"
echo 'use <BOSL2/std.scad> cuboid(10);' | openscad -o /tmp/probe.png --render --hardwarnings -
```

**Version verification performed this session:**
- `openscad --version` → `2026.06.12` `[VERIFIED]`
- BOSL2 `v2.0.745` published 2026-06-21, default branch `master`, BSD-2-Clause `[VERIFIED: GitHub API]`
- QuackWorks default branch `main`, pushed 2026-02-04, language OpenSCAD, license NOASSERTION `[VERIFIED: GitHub API]`
- Gridfinity Rebuilt `2.0.0` (2025-09-01) — *not needed in Phase 2* (organizers); listed for completeness `[VERIFIED: GitHub API]`

## Package Legitimacy Audit

> All "packages" here are git submodules (source repos) + Homebrew cask + one PyPI lib already installed. No npm/PyPI install of unknown packages occurs in Phase 2. slopcheck (a JS/Py registry tool) is not applicable to git-submodule source dependencies; legitimacy was established by resolving each against its canonical GitHub org and verifying license + activity via the GitHub API.

| Dependency | Source | Age / Activity | Repo | Verification | Disposition |
|---------|----------|-----|-------------|-----------|-------------|
| OpenSCAD | Homebrew cask `openscad@snapshot` | 2026.06.12; 1,914 installs/30d | openscad/openscad | `brew info` + `--version` on installed binary | Approved (installed) |
| BOSL2 | github.com/BelfrySCAD/BOSL2 | tag v2.0.745, 2026-06-21; pushed 2026-06-23 | BelfrySCAD (canonical) | GitHub API; BSD-2-Clause | Approved (pin tag) |
| QuackWorks | github.com/AndyLevesque/QuackWorks | main, pushed 2026-02-04 | AndyLevesque (canonical, named in CLAUDE.md) | GitHub API; license NOASSERTION | Approved (pin commit SHA) — review custom license before any redistribution |
| PyYAML | PyPI (already in `.venv`) | 6.0.3 | yaml/pyyaml | Imported successfully in venv | Approved (already installed) |

**Packages removed due to slopcheck [SLOP] verdict:** none (not applicable — git-submodule sourcing).
**Packages flagged [SUS]:** none. *Note:* QuackWorks carries a non-standard (NOASSERTION) license — the planner should add a `checkpoint:human-verify` to confirm the license permits the intended use before the v2 organizer phases, though for Phase 2 it is only pinned (no code/redistribution).

## Architecture Patterns

### System Architecture Diagram

```
                    design-system/tokens.yaml  (pinned brand snapshot — source of truth)
                              │
                              │  scripts/sync-colors.py  (yaml.safe_load → COLOR_* hex)
                              ▼
   [hand-edited dims]   params.scad  (ROOT, leaf-level: include nothing)
   // ESTIMATED ───────►  ROOM_W/D/H, WALL_T, DOOR_*, WINDOW_*, OUTLET_*, SCALE=1/25,
                          $fn defaults, + GENERATED COLOR_* managed block
                              │
                              │  include <../params.scad>   (NEVER use — ADR-001)
                              ▼
   models/lib/BOSL2 ┄┄┄►  models/shell.scad   (composable: floor_base() + wall_N/S/E/W()
   (pinned, NOT used        │                   with connector_female PHASE-6-STUB;
    by v1 shell)            │                   door/window via difference(); outlet marks;
   OPENSCADPATH=models/lib  │                   top-level room() assembly call)
                              │
                              │  Makefile `renders:`  (one command, no GUI)
                              │  openscad --render --backend Manifold --hardwarnings
                              │           -D '$fn=64' --projection {o|p} --camera …
                              │           --autocenter --viewall --imgsize …
                              │           --summary geometry --summary-file -
                              ▼
                       ┌──────────────┴───────────────┐
                       ▼                               ▼
            renders/floor-plan.png          renders/perspective.png   (COMMITTED artifacts)
                       │                               │
                       └────────► validation gate ◄────┘
                          summary JSON facets>0  ⇒ proves F6 (preview ⇒ geometry:null)
                          sips dims == expected   ⇒ PNG valid & sized
                          --hardwarnings exit≠0   ⇒ missing-submodule = hard fail
```

### Recommended Project Structure
```
params.scad                  # ROOT — single source of truth, leaf-level (includes nothing)
models/
├── shell.scad               # Phase 2: composable room shell; include <../params.scad>
├── lib/                     # submodules (OPENSCADPATH target)
│   ├── BOSL2/               #   pinned v2.0.745  (not consumed by v1 shell)
│   └── QuackWorks/          #   pinned main commit (organizers — v2)
└── stl/                     # Phase 6 committed STL exports (.gitignore already anticipates)
renders/                     # Phase 2 committed PNGs (floor-plan.png, perspective.png)
scripts/
├── generate-labels.py       # existing — pattern to mirror
└── sync-colors.py           # NEW — tokens.yaml → COLOR_* managed block in params.scad
Makefile                     # EXTEND existing renders: stub; add sync-colors + verify targets
```

**Naming note for the planner:** ROADMAP Phase 3 SC says `model/furniture/` (singular `model/`); CLAUDE.md and `.gitignore` (`models/stl/`) use plural `models/`. **Recommend plural `models/`** to match `.gitignore` and CLAUDE.md; flag the singular in ROADMAP as a typo to reconcile. `[ASSUMED]` that plural is intended — low risk.

**Path arithmetic (important for ADR-001 `include`):** `params.scad` at root; `models/shell.scad` uses `include <../params.scad>`. A future `models/furniture/desk.scad` uses `include <../../params.scad>` (matches ADR-001's two-dot example). `OPENSCADPATH=$(PWD)/models/lib` makes `use <BOSL2/std.scad>` resolve to `models/lib/BOSL2/std.scad` — **verified** with a stand-in lib this session.

### Pattern 1: Composable shell with a single top-level assembly (ADR-003 + ADR-001 compatible)
**What:** Define `floor_base()` and per-wall modules with a `connector_female` stub; add ONE top-level `room()` call so the file renders directly in Phase 2 *and* can be `use`d by Phase 3 zone files (where `use` ignores the top-level call → no ghost geometry).
**When to use:** This phase's `models/shell.scad`.
**Example:**
```openscad
// models/shell.scad
include <../params.scad>          // ADR-001: include (NOT use) — exports all constants

// PHASE-6-STUB: connector_female is a placeholder; real joinery geometry lands in Phase 6.
module wall_north(connector_female = true) {
    // outer wall slab, then subtract the window opening
    difference() {
        cube([ROOM_W, WALL_T, ROOM_H]);
        translate([WINDOW_X, -1, WINDOW_SILL])
            cube([WINDOW_W, WALL_T + 2, WINDOW_H]);
    }
}
module wall_south(connector_female = true) {            // door cutout
    difference() {
        cube([ROOM_W, WALL_T, ROOM_H]);
        translate([DOOR_X, -1, 0]) cube([DOOR_W, WALL_T + 2, DOOR_H]);
    }
}
module wall_east(connector_female = true) { cube([WALL_T, ROOM_D, ROOM_H]); }
module wall_west(connector_female = true) { cube([WALL_T, ROOM_D, ROOM_H]); }
module floor_base() { cube([ROOM_W, ROOM_D, WALL_T]); }

module room() {
    color(COLOR_SURFACE) floor_base();                 // base tone — NOT a type ink (ADR-004)
    color(COLOR_PAPER) {                               // cream walls — base tone, semantics-safe
        wall_south();
        translate([0, ROOM_D - WALL_T, 0]) wall_north();
        wall_west();
        translate([ROOM_W - WALL_T, 0, 0]) wall_east();
    }
}
room();   // top-level: renders directly in Phase 2; ignored when `use`d in Phase 3
```
*Source pattern: ADR-003 module signatures + verified `color()`/`difference()` render this session.*

### Pattern 2: Generated `COLOR_*` managed block in `params.scad`
**What:** `scripts/sync-colors.py` reads `tokens.yaml` (via `yaml.safe_load`, mirroring `generate-labels.py`) and rewrites only the region between marker comments in `params.scad`, leaving hand-edited dims untouched. This keeps `params.scad` leaf-level (ADR-001 — it `include`s nothing) while making `COLOR_*` verifiably derived from `tokens.yaml`.
**When to use:** CODE-02 colour wiring.
**Example (managed-block shape in `params.scad`):**
```openscad
// ── BEGIN GENERATED COLORS — from design-system/tokens.yaml. Do not edit by hand. ──
// Regenerate: make sync-colors
COLOR_PAPER     = "#f5efe2";   // base.paper  — background / cream (base tone, no type meaning)
COLOR_INK       = "#1a1820";   // base.ink    — structure / near-black
COLOR_SURFACE   = "#ede7d5";   // base.surface— card / floor
COLOR_SIGNAL    = "#c63c82";   // type: signal (magenta)   — USE ONLY for signal-typed content
COLOR_PROBE     = "#4a2a57";   // type: probe (aubergine)  — The Bench identity ink
COLOR_PULSE     = "#e59a7d";   // type: pulse (soft coral)
COLOR_BROADCAST = "#ec6a43";   // type: broadcast (persimmon)
COLOR_MODULE    = "#d7a53a";   // type: module (amber)
COLOR_CADENCE   = "#8a5410";   // type: cadence (brown)
COLOR_COMPONENT = "#15807c";   // type: component (teal)
COLOR_SCHEMATIC = "#2e7d52";   // type: schematic (green)
// reserved/unbound — present but MUST NOT be used until the Board assigns them (ADR-004):
// COLOR_COBALT = "#2f5da8"; COLOR_INDIGO = "#5b53b0";
// ── END GENERATED COLORS ──
```
*Precedent: this repo already uses the "managed block, do not edit" pattern (CLAUDE.md Developer Profile block).* `[VERIFIED: generate-labels.py uses yaml.safe_load; this mirrors it]`

### Anti-Patterns to Avoid
- **Monolithic `linear_extrude(polygon(...))` room** — forbidden by ADR-003; forces a Phase 6 rewrite.
- **`use <params.scad>`** — silently nulls every constant (ADR-001); degenerate geometry that still "renders."
- **Trusting OpenSCAD's exit code** — a missing submodule warns but exits `0` (verified). Always `--hardwarnings` + assert `facets>0`.
- **Committing a `--preview` PNG** — F5/ThrownTogether is not a true render (SC-4). Detectable: preview's `--summary geometry` is `null`.
- **Decorative use of a type ink on the shell** — ADR-004; use base tones (paper/surface/ink) for the v1 shell.
- **Raising `$fn` inside modules or globally in source** — ADR-001; raise only via Makefile `-D '$fn=64'` for committed renders.
- **Pointing `OPENSCADPATH` at `models/lib/BOSL2`** — it must point at the *parent* `models/lib` so `use <BOSL2/std.scad>` resolves (verified).

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Headless PNG generation | A screenshot/GUI-automation script | `openscad -o file.png --render …` | Native, deterministic, no display needed (verified) |
| Proving a render is F6 not F5 | Pixel-diffing or heuristics on the PNG | `--summary geometry --summary-file -` → assert `facets>0` | Preview emits `geometry:null`; render emits real facets (verified, decisive) |
| Failing on a broken/missing submodule | Custom path-existence checks | `--hardwarnings` (exit≠0 on warnings) + `facets>0` assert | OpenSCAD exits `0` on missing libs by default (verified trap) |
| Incremental rebuild of renders | Custom mtime tracking | `openscad -d file.png.d` (Make deps file) | Emits standard Make dependency incl. all `include`d files (verified) |
| Raising curve resolution for final renders | Editing `$fn` in source then reverting | `-D '$fn=64'` on the CLI | One-shot override, no source churn (verified; ADR-001 mandates this) |
| PNG dimension/validity check | Parsing PNG bytes | `sips -g pixelWidth -g pixelHeight` (or `file`) | macOS-native; no ImageMagick present (verified) |
| Bare-room geometry | BOSL2 attachment scaffolding | `cube` + `difference()` | A 4-wall box with cutouts needs no library; keep v1 dependency-free |
| YAML→`.scad` colour codegen | A new bespoke parser | Reuse `generate-labels.py`'s `yaml.safe_load` pattern | Proven, secure (no `yaml.load`), already in-repo |

**Key insight:** OpenSCAD's own CLI already provides every primitive the pipeline's *correctness gates* need (`--summary`, `--hardwarnings`, `-d`, `-D`). The risk in this domain is not missing tooling — it is OpenSCAD's *silent-success* defaults (undef variables, missing libs, preview-vs-render) that produce plausible-looking wrong output. Validation must be explicit and assert positive geometry, never rely on exit status.

## Common Pitfalls

### Pitfall 1: Missing submodule renders empty but exits 0 (silent success)
**What goes wrong:** Before submodules are checked out (e.g., fresh clone without `--recursive`), `use <BOSL2/std.scad>` warns "Can't open library" but OpenSCAD **exits 0** and produces a PNG of empty geometry.
**Why it happens:** OpenSCAD treats unresolved libraries and `undef` as non-fatal by default.
**How to avoid:** Run every committed render with `--hardwarnings`; additionally assert `facets>0` from `--summary geometry`. Document `git submodule update --init --recursive` in setup.
**Warning signs:** A render whose `--summary geometry` is `null` or has `facets:0`; a suspiciously tiny PNG file size.
`[VERIFIED: reproduced this session — WARNING + exit 0 + 0-byte geometry cache]`

### Pitfall 2: `use <params.scad>` silently nulls all constants
**What goes wrong:** A model file uses `use` instead of `include`; `ROOM_W`, `COLOR_*` etc. become `undef`; geometry is degenerate but the file still "renders."
**Why it happens:** `use` imports modules/functions only — never variables (ADR-001).
**How to avoid:** A grep gate (Validation Architecture) that fails if any `.scad` contains `use <…params.scad>`; assert each model file begins `include <…/params.scad>`.
**Warning signs:** Zero-size bounding box in `--summary geometry`.

### Pitfall 3: Committing a preview (F5) instead of a render (F6)
**What goes wrong:** Omitting `--render` (or using `--preview`) commits a ThrownTogether image — not a true Manifold render (violates SC-4).
**Why it happens:** `--preview` and `--render` are both valid PNG paths; the difference is invisible in casual inspection.
**How to avoid:** Makefile always passes `--render --backend Manifold`; validation asserts `--summary geometry` is non-null with `facets>0`; a grep gate forbids `--preview` in the Makefile.
**Warning signs:** `--summary geometry` returns `null`.
`[VERIFIED: --preview → geometry:null; --render → facets:N]`

### Pitfall 4: `COLOR_*` drift from `tokens.yaml` (and the ADR-004 confusion)
**What goes wrong:** Hand-typed `COLOR_*` hex diverges from `tokens.yaml`; or a planner reads ADR-004's "`make sync-tokens` is a v2 idea" as forbidding *any* colour automation in Phase 2.
**Why it happens:** ADR-004 defers the **Board→`tokens.yaml`** upstream sync to v2. The **`tokens.yaml`→`params.scad` `COLOR_*`** generation is a *different, fully in-repo, downstream* direction and is **not** deferred — it crosses no Board boundary.
**How to avoid:** Generate the `COLOR_*` managed block from `tokens.yaml` (Pattern 2) and add a `--check` mode used in validation: re-read `tokens.yaml`, assert each `COLOR_*` in `params.scad` equals the source hex.
**Warning signs:** A `make sync-colors` run produces a non-empty git diff (means `params.scad` had drifted).

### Pitfall 5: Camera framing vs. estimated dims
**What goes wrong:** Hard-coded camera distances frame the room poorly, and re-frame badly when Phase 4 swaps in real dims.
**Why it happens:** Absolute camera distance is dimension-sensitive.
**How to avoid:** Always pass `--autocenter --viewall` so framing auto-fits whatever `params.scad` holds. The camera *angles* (rotation) still need a one-time visual tune.
**Warning signs:** Object tiny/clipped in the PNG.
`[VERIFIED: --autocenter --viewall produced correctly framed PNGs for the 3600×4200×2400 test box]`

### Pitfall 6: ASCII vs binary STL / colorscheme background (deferred but worth flagging)
**What goes wrong (future):** Phase 6 STL defaults to ASCII (large); Phase 3 on-brand renders inherit Cornfield's blue gradient background.
**How to avoid (note for later phases):** Phase 6 use `--export-format binstl`; Phase 3 handle background via a backdrop or `--colorscheme`. **Not a Phase 2 concern** — Phase 2 only needs valid PNGs.

## Code Examples

Verified against the installed `openscad` 2026.06.12 this session.

### Top-down orthographic floor-plan render (F6, Manifold)
```bash
OPENSCADPATH="$(PWD)/models/lib" openscad \
  -o renders/floor-plan.png \
  --render --backend Manifold --hardwarnings \
  -D '$fn=64' \
  --projection o \
  --camera 0,0,10000,0,0,0,12000 --autocenter --viewall \
  --imgsize 1200,1200 \
  --summary geometry --summary-file - \
  models/shell.scad
# stdout: {"geometry":{"dimensions":3,"facets":N,...}}  ← N>0 proves F6
```

### Perspective render (F6, Manifold)
```bash
OPENSCADPATH="$(PWD)/models/lib" openscad \
  -o renders/perspective.png \
  --render --backend Manifold --hardwarnings \
  -D '$fn=64' \
  --projection p \
  --camera 0,0,0,55,0,25,12000 --autocenter --viewall \
  --imgsize 1600,1200 \
  models/shell.scad
```
*Note: `--camera` 7-arg form is `transX,transY,transZ,rotX,rotY,rotZ,dist`; with `--viewall` the distance auto-fits. The rotation angles for a clean top-down vs. ¾ perspective are a one-time visual tune (mechanics verified; exact angles `[ASSUMED]`, ~`0,0,0` for top, ~`55,0,25` for perspective per CLAUDE.md + this session's working values).*

### Makefile `renders` target (extends existing stub)
```makefile
OPENSCAD := openscad
OPENSCADPATH := $(PWD)/models/lib
export OPENSCADPATH
SHELL_SCAD := models/shell.scad
RENDER_FLAGS := --render --backend Manifold --hardwarnings -D '$$fn=64'   # $$ escapes $ for Make

renders: renders/floor-plan.png renders/perspective.png

renders/floor-plan.png: $(SHELL_SCAD) params.scad | renders
	$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection o \
	  --camera 0,0,10000,0,0,0,12000 --autocenter --viewall --imgsize 1200,1200 \
	  --summary geometry --summary-file - $(SHELL_SCAD) | tee /tmp/scad-summary.json
	@python3 -c "import json,sys; d=json.load(open('/tmp/scad-summary.json')); \
	  g=d.get('geometry'); assert g and g.get('facets',0)>0, 'NOT an F6 render (preview/empty geometry)'; \
	  print('F6 OK: facets=%d' % g['facets'])"

renders/perspective.png: $(SHELL_SCAD) params.scad | renders
	$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection p \
	  --camera 0,0,0,55,0,25,12000 --autocenter --viewall --imgsize 1600,1200 $(SHELL_SCAD)

renders:
	@mkdir -p renders

sync-colors:
	@python3 scripts/sync-colors.py            # rewrites COLOR_* managed block in params.scad
```

### `sync-colors.py` core (mirrors generate-labels.py security pattern)
```python
import yaml, pathlib, re
TOKENS = pathlib.Path("design-system/tokens.yaml")
PARAMS = pathlib.Path("params.scad")
BEGIN = "// ── BEGIN GENERATED COLORS"
END   = "// ── END GENERATED COLORS ──"

def load():
    with open(TOKENS, encoding="utf-8") as f:
        return yaml.safe_load(f)          # safe_load only — never yaml.load (ASVS V5)
# build COLOR_* lines from t["base"], t["types"], t["reserved"]; splice between BEGIN/END
# in PARAMS, leaving hand-edited dimension lines untouched.
# Add a --check flag: assert existing block == freshly generated, else exit 1.
```

### Submodule add + pin (CODE-01)
```bash
git submodule add https://github.com/BelfrySCAD/BOSL2.git models/lib/BOSL2
git -C models/lib/BOSL2 checkout v2.0.745
git submodule add https://github.com/AndyLevesque/QuackWorks.git models/lib/QuackWorks
git -C models/lib/QuackWorks checkout $(git -C models/lib/QuackWorks rev-parse origin/main)
git add .gitmodules models/lib && git commit -m "chore: pin BOSL2 v2.0.745 + QuackWorks"
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| CGAL backend (slow F6) | **Manifold default backend** | OpenSCAD 2023+; default in this snapshot | Complex models render in seconds; `--render` is fast enough to run in `make` every commit |
| `--render` requires CGAL toggle | `--render` (no arg) = full geometry on default Manifold | This snapshot | Simple, single-flag F6 from CLI (verified) |
| 2021.01 stable cask | `openscad@snapshot` 2026.06.12 | bare cask deprecated, disabled 2026-09-01 | Must use `@snapshot`; QuackWorks/BOSL2 need it |
| Eyeballing F6 vs F5 | `--summary geometry` JSON gate | available now | Render-correctness becomes a machine assertion |

**Deprecated/outdated:**
- Bare `brew install --cask openscad` (2021.01) — deprecated, incompatible with QuackWorks. Use `@snapshot`.
- The brief's "OpenSCAD is NOT yet installed" — **stale**; it is installed (2026.06.12) on this machine. CODE-01's remaining work is documentation + submodules + path wiring.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | `models/` (plural) is the intended dir, not ROADMAP's `model/furniture/` | Recommended Project Structure | Low — cosmetic; reconcile with ROADMAP. `.gitignore`/CLAUDE.md both use plural. |
| A2 | Exact camera rotation angles (top `~0,0,0`; perspective `~55,0,25`) | Code Examples | Low — `--autocenter --viewall` guarantees framing; only aesthetic angle needs a one-time tune. Render *mechanics* verified. |
| A3 | Room shell needs no BOSL2 in v1 | Standard Stack / Don't Hand-Roll | Low — a 4-wall box with cutouts is plain-primitive; if rounding is later wanted, add `use <BOSL2/std.scad>` then. |
| A4 | `COLOR_*` naming map (paper/ink/surface + 8 type inks) | Pattern 2 | Low — derived directly from `tokens.yaml` keys; names are a convention the planner can adjust. |
| A5 | QuackWorks pinned to `main` HEAD is acceptable (no release tags exist) | Standard Stack | Low — it is not consumed by Phase 2 code; pin records a reproducible SHA. |
| A6 | Generated managed block (vs. manual mirror) is the preferred `COLOR_*` mechanism | Pattern 2 / Alternatives | Low — both satisfy SC-2; generated is drift-proof. Planner may choose manual+validation if thinner is preferred. |

## Open Questions (RESOLVED — adopted by the Phase 2 plans)

> All four were resolved before planning and the recommendations were adopted in
> the PLAN.md files: plural `models/`; generated `COLOR_*` block + `--check`;
> `renders/` created by the Makefile (no committed empty dir); outlets as
> low-relief `OUTLET_*` marks. Kept here for traceability.

1. **`model/` vs `models/` directory name** — What we know: `.gitignore` (`models/stl/`) and CLAUDE.md (`models/lib/`) use plural; ROADMAP Phase 3 SC uses singular `model/furniture/`. Recommendation: use plural `models/`; reconcile ROADMAP wording in passing.
2. **`COLOR_*` mechanism: generated vs. manual** — What we know: SC-2 requires "wired from tokens.yaml" (verifiable equality), ADR-004 defers only the *Board→tokens.yaml* automation. Recommendation: generated managed block + `--check` validation (Pattern 2); acceptable fallback is manual mirror + a validation assertion. Either satisfies SC-2.
3. **Does Phase 2 commit the empty `models/stl/` and `renders/` dirs, or create on first run?** Recommendation: let `make renders` create `renders/` (Makefile order-only prereq shown); `models/stl/` is Phase 6 — leave a `.gitkeep` only if desired.
4. **Outlet representation** — What we know: CODE-03 lists "outlets." Recommendation: model outlets as small low-relief marks/cutouts on walls driven by `OUTLET_*` params; at 1:25 print scale (≤2 mm features) they are render-only annotations, not printed detail (ADR-002 note). Confirm depth in planning.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| OpenSCAD (snapshot) | CODE-01/03/05 renders | ✓ | 2026.06.12 | none needed |
| Homebrew | CODE-01 install doc | ✓ | present (`/opt/homebrew/bin/brew`) | — |
| git (submodules) | CODE-01 | ✓ | 2.50.1 | — |
| python3 + PyYAML | `sync-colors.py` | ✓ | 3.14.6 / PyYAML 6.0.3 | manual mirror (no script) |
| Manifold backend | SC-4 (F6) | ✓ | default in snapshot | `--backend Manifold` explicit (redundant safety) |
| `sips` (PNG dims) | validation | ✓ | macOS native | `file` parse; or `--summary` bounding-box |
| BOSL2 submodule | CODE-01 (toolchain) | ✗ (not added) | target v2.0.745 | n/a — must add (not consumed by v1 shell) |
| QuackWorks submodule | CODE-01 (toolchain) | ✗ (not added) | target main HEAD | n/a — must add (not consumed by v1 shell) |
| ImageMagick `identify` | (optional PNG check) | ✗ | — | `sips` (present) |
| yamllint | existing `validate` | ✓ | 1.38.0 | — |
| pytest | (would-be test runner) | ✗ (not in venv) | — | standalone-script tests (existing `test_generate_labels.py` pattern: `python3 scripts/test_*.py`) |

**Missing dependencies with no fallback:** none that block — the only "missing" items are the two submodules, which Phase 2 *adds* as deliverables (CODE-01).
**Missing dependencies with fallback:** ImageMagick → `sips`; pytest → standalone assertion scripts.

## Validation Architecture

Test framework: this is a Make + shell + small-python project. There is **no pytest** (verified absent); the existing test (`scripts/test_generate_labels.py`) is a **standalone assertion script** run via `python3 scripts/test_*.py`. Phase 2 validation follows the same model: Make targets + shell/python assertions. Geometry "tests" are render-smoke gates using OpenSCAD's own `--summary`.

### Test Framework
| Property | Value |
|----------|-------|
| Framework | GNU Make targets + standalone python assertion scripts (no pytest) |
| Config file | `Makefile` (root) |
| Quick run command | `make renders` (smoke: produces PNGs, asserts F6 via summary) |
| Full suite command | `make validate && make sync-colors-check && make verify && make renders` |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CODE-01 | `openscad@snapshot` pinned version present | smoke | `openscad --version \| grep -q 2026.06.12` | ✅ binary present |
| CODE-01 | BOSL2 + QuackWorks submodules registered | unit | `grep -q 'models/lib/BOSL2' .gitmodules && grep -q 'models/lib/QuackWorks' .gitmodules` | ❌ Wave 0 (`.gitmodules`) |
| CODE-01 | `OPENSCADPATH` resolves a lib | integration | `OPENSCADPATH=models/lib openscad -o /tmp/p.png --render --hardwarnings -D 'x=1' <(echo 'use <BOSL2/std.scad> cuboid(1);')` exit 0 | ❌ Wave 0 (after submodule add) |
| CODE-02 | `params.scad` at root, leaf-level | unit | `test -f params.scad && ! grep -qE '^\s*(include\|use)\s*<' params.scad` | ❌ Wave 0 |
| CODE-02 | every dimension marked `// ESTIMATED` | unit | `scripts/check-estimated.py` (assert each non-color/non-SCALE numeric assignment line carries `// ESTIMATED`) | ❌ Wave 0 |
| CODE-02 | `COLOR_*` equal to `tokens.yaml` | unit | `python3 scripts/sync-colors.py --check` | ❌ Wave 0 |
| CODE-02 | no file does `use <params.scad>`; models `include` it | unit | `! grep -rnE 'use\s*<[^>]*params\.scad' . ; grep -q 'include <../params.scad>' models/shell.scad` | ❌ Wave 0 |
| CODE-03 | shell is composable (not monolithic) | unit | `grep -qE 'module wall_(north\|south\|east\|west)' models/shell.scad && grep -q 'connector_female' models/shell.scad && ! grep -q 'linear_extrude' models/shell.scad` | ❌ Wave 0 |
| CODE-03 | door + window cutouts present | unit | `grep -qE 'DOOR_|WINDOW_' models/shell.scad` | ❌ Wave 0 |
| CODE-03 | shell renders to non-empty geometry | integration | render + assert `geometry.facets>0` (below) | ❌ Wave 0 |
| CODE-05 | `make renders` emits both PNGs | smoke | `make renders && test -s renders/floor-plan.png && test -s renders/perspective.png` | ❌ Wave 0 |
| CODE-05 | PNGs are valid + correctly sized | unit | `sips -g pixelWidth renders/floor-plan.png \| grep -q 1200` (or `file` check for `PNG image data`) | ❌ Wave 0 |
| CODE-05 | committed render is F6 not F5 | integration | render with `--summary geometry --summary-file -`; assert JSON `geometry.facets>0` (preview ⇒ `null`) | ❌ Wave 0 |
| CODE-05 | Makefile never uses `--preview`; uses `--render --backend Manifold --hardwarnings` | unit | `! grep -q -- '--preview' Makefile && grep -q -- '--render' Makefile && grep -q 'Manifold' Makefile` | ❌ Wave 0 |

### Sampling Rate
- **Per task commit:** `make renders` (fast under Manifold — sub-second on this geometry; verified ~0.05 s for the test box) + the F6 facets assertion.
- **Per wave merge:** `make validate && python3 scripts/sync-colors.py --check && make verify` (the grep/assert bundle) `&& make renders`.
- **Phase gate:** full suite green + both PNGs committed + `git submodule status` clean before `/gsd:verify-work`.

### Wave 0 Gaps
- [ ] `params.scad` (root) — dims `// ESTIMATED`, `SCALE=1/25`, `$fn` defaults, `COLOR_*` managed block (CODE-02)
- [ ] `.gitmodules` + `models/lib/BOSL2` (v2.0.745) + `models/lib/QuackWorks` (main SHA) (CODE-01)
- [ ] `models/shell.scad` — composable shell with `connector_female` stub, door/window/outlets (CODE-03)
- [ ] `scripts/sync-colors.py` (+ `--check` mode) — tokens→`COLOR_*` (CODE-02)
- [ ] `scripts/check-estimated.py` — assert every dimension carries `// ESTIMATED` (CODE-02)
- [ ] Makefile: real `renders:` target (replace stub) + `sync-colors` + `sync-colors-check` + `verify` (grep gates) targets (CODE-05)
- [ ] `renders/` directory (created by Makefile order-only prereq)
- [ ] Setup docs: `git submodule update --init --recursive` + `brew install --cask openscad@snapshot` in README/CONTRIBUTING (CODE-01 reproducibility)

## Security Domain

> `security_enforcement` not explicitly set in config → treated as enabled. This phase is local CAD tooling with no network surface, no auth, no user input at runtime. The only relevant control is input parsing of the trusted-but-version-controlled `tokens.yaml`.

### Applicable ASVS Categories
| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | no auth surface |
| V3 Session Management | no | no sessions |
| V4 Access Control | no | local files only |
| V5 Input Validation / Deserialization | yes | `yaml.safe_load` only in `sync-colors.py` (never `yaml.load`) — already the project convention in `generate-labels.py` |
| V6 Cryptography | no | no secrets/crypto |
| Supply chain | yes | Pin submodules to exact tag/SHA (BOSL2 v2.0.745, QuackWorks SHA); review QuackWorks NOASSERTION license before v2 redistribution |

### Known Threat Patterns for this stack
| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Malicious YAML object instantiation | Tampering / EoP | `yaml.safe_load` (enforced; mirrors existing script) |
| Untrusted submodule / wrong upstream | Tampering | Add only canonical orgs (BelfrySCAD, AndyLevesque); pin tag/SHA; commit `.gitmodules` |
| Supply-chain drift on float `main` | Tampering | Pin QuackWorks to a SHA, not a moving branch |

## Sources

### Primary (HIGH confidence)
- Installed binary `openscad --version` / `--help` (2026.06.12) — backend default, `--render`/`--preview`/`--summary`/`--hardwarnings`/`-D`/`-d`/`--camera`/`--projection`/`--imgsize` semantics, all **executed and verified this session**
- Live `--render` vs `--preview` `--summary geometry` outputs (facets vs `null`) — **reproduced this session**
- OPENSCADPATH resolution + missing-lib exit-0 behavior — **reproduced this session**
- GitHub API: BelfrySCAD/BOSL2 (v2.0.745, 2026-06-21, BSD-2-Clause); AndyLevesque/QuackWorks (main, 2026-02-04, NOASSERTION); kennetek/gridfinity-rebuilt-openscad (2.0.0)
- `brew info --cask openscad@snapshot` (2026.06.12, installed)
- Repo files: ADR-001/002/003/004, `tokens.yaml`, `Makefile`, `.gitignore`, `scripts/generate-labels.py`, REQUIREMENTS.md, ROADMAP.md
- OpenSCAD CLI manual: https://files.openscad.org/documentation/manual/Using_OpenSCAD_in_a_command_line_environment.html

### Secondary (MEDIUM confidence)
- Homebrew cask pages (deprecation of bare cask, disable date 2026-09-01) — via project's own STACK research SUMMARY
- OpenSCAD include/use semantics — https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/Include_Statement (corroborates ADR-001)

### Tertiary (LOW confidence)
- Exact aesthetic camera rotation angles for top-down vs. perspective (`[ASSUMED]`; mechanics verified, framing needs a one-time visual tune)

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — every version verified against the installed binary and the live GitHub API this session
- Architecture: HIGH — derived directly from accepted ADRs + verified render mechanics
- Pitfalls: HIGH — the four load-bearing traps (silent missing-lib, use-vs-include undef, preview-vs-render, F6 gate) were each reproduced this session
- Validation: HIGH — every gate maps to a command verified to behave as described

**Research date:** 2026-06-27
**Valid until:** 2026-07-27 (stable toolchain; re-verify only if `openscad@snapshot` bumps a major snapshot or BOSL2/QuackWorks change pinned versions)
