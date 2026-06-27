# the-bench Makefile
# ──────────────────────────────────────────────────────────────────────────────
# Build pipeline for the design-system → physical pipeline.
# Phase 1 targets: validate (YAML lint + schema smoke) and labels (SVG generator).
# Phase 2+: renders (OpenSCAD headless CLI F6/Manifold), sync-colors, verify.
#
# Prerequisites: yamllint (brew install yamllint), python3 + PyYAML (pip install PyYAML)
#                openscad@snapshot (brew install --cask openscad@snapshot)
# ──────────────────────────────────────────────────────────────────────────────

PYTHON   := python3
OPENSCAD := openscad

TOKENS    := design-system/tokens.yaml
LABELS    := design-system/labels/the-bench-labels.svg
GENERATOR := scripts/generate-labels.py

# ── Phase 2: OpenSCAD render pipeline vars ────────────────────────────────────
# OPENSCADPATH exported so openscad CLI can resolve use <BOSL2/std.scad> etc.
# (Not consumed by shell.scad in Phase 2, but wired now for CODE-01 correctness.)
OPENSCADPATH := $(PWD)/models/lib
export OPENSCADPATH

# WR-06: per-repo build dir for OpenSCAD --summary-file output.
# Using $(CURDIR) (Make-intrinsic) keeps this portable and avoids /tmp races.
SUMMARY_DIR := $(CURDIR)/.build

SHELL_SCAD     := models/shell.scad
PARAMS         := params.scad
OVERVIEW_SCAD  := models/overview.scad
FURNITURE_SCAD := $(wildcard models/furniture/*.scad)
SYNC_COLORS := scripts/sync-colors.py

# $$fn=64: $$ escapes $ for Make; shell receives -D '$fn=64' at render time.
# --render --backend Manifold: F6 true Manifold render (not a fast-preview mode).
# --hardwarnings: exit non-zero on any warning (missing lib, undef, etc.) — CODE-01.
RENDER_FLAGS := --render --backend Manifold --hardwarnings -D '$$fn=64'

.PHONY: validate labels renders sync-colors sync-colors-check check-estimated verify clean help

# ── validate ──────────────────────────────────────────────────────────────────
# Run yamllint on tokens.yaml, then assert exactly 8 Signal Path type keys.
validate:
	@echo "── validate: tokens.yaml ────────────────────────────────────────────────"
	yamllint $(TOKENS)
	@$(PYTHON) -c "\
import yaml, sys; \
t = yaml.safe_load(open('$(TOKENS)')); \
assert isinstance(t, dict), 'tokens.yaml is empty or not a mapping'; \
types = t.get('types') or {}; \
assert len(types) == 8, f'Expected 8 type keys, found {len(types)}: {list(types.keys())}'; \
print('types: OK (8 types)')"
	@echo "── validate: PASSED ─────────────────────────────────────────────────────"

# ── labels ────────────────────────────────────────────────────────────────────
# Generate the wordmark + 8-label ink-legend SVG from tokens.yaml.
labels:
	@echo "── labels: generating SVG from tokens.yaml ──────────────────────────────"
	$(PYTHON) $(GENERATOR)
	@test -s $(LABELS) || { echo "ERROR: $(LABELS) is empty or missing"; exit 1; }
	@$(PYTHON) -c "import xml.dom.minidom; xml.dom.minidom.parse('$(LABELS)'); print('SVG well-formed XML: OK')"
	@echo "── labels: PASSED — $(LABELS) generated ─────────────────────────────────"

# ── renders ───────────────────────────────────────────────────────────────────
# One-command F6/Manifold headless renders; proves geometry with --summary facets>0.
# Both PNGs use --autocenter --viewall so framing survives Phase 4 dimension updates.
# Makefile exclusively uses --render (F6) and never a fast-preview flag (verified by the 'verify' target).
renders: renders/floor-plan.png renders/perspective.png

# Floor-plan: top-down orthographic (--projection o), 1200×1200 px.
# F6 gate: --summary geometry written to temp file; Python asserts facets>0.
# A fast-preview or missing-submodule empty render emits geometry:null — caught here.
renders/floor-plan.png: $(OVERVIEW_SCAD) $(FURNITURE_SCAD) $(SHELL_SCAD) $(PARAMS)
	@mkdir -p renders $(SUMMARY_DIR)
	@echo "── renders: floor-plan (F6 / Manifold) ─────────────────────────────────"
	$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection o \
	  --camera 0,0,10000,0,0,0,12000 --autocenter --viewall --imgsize 1200,1200 \
	  --summary geometry --summary-file $(SUMMARY_DIR)/floor-plan-summary.json $(OVERVIEW_SCAD)
	@$(PYTHON) -c "\
import json,sys; \
d=json.load(open('$(SUMMARY_DIR)/floor-plan-summary.json')); \
g=d.get('geometry'); \
assert g and g.get('facets',0)>0, 'NOT an F6 render — geometry null or facets=0'; \
print('F6 OK: facets=%d' % g['facets'])"
	@test -s $@ || { echo "ERROR: $@ is empty or missing"; exit 1; }
	@echo "── renders: floor-plan.png PASSED ───────────────────────────────────────"

# Perspective: 3/4 view (--projection p), 1600×1200 px.
# F6 gate: --summary geometry written to SUMMARY_DIR; Python asserts facets>0
# (same gate as floor-plan — a degenerate/empty-geometry render is caught here too).
renders/perspective.png: $(OVERVIEW_SCAD) $(FURNITURE_SCAD) $(SHELL_SCAD) $(PARAMS)
	@mkdir -p renders $(SUMMARY_DIR)
	@echo "── renders: perspective (F6 / Manifold) ─────────────────────────────────"
	$(OPENSCAD) -o $@ $(RENDER_FLAGS) --projection p \
	  --camera 0,0,0,55,0,25,12000 --autocenter --viewall --imgsize 1600,1200 \
	  --summary geometry --summary-file $(SUMMARY_DIR)/perspective-summary.json $(OVERVIEW_SCAD)
	@$(PYTHON) -c "\
import json,sys; \
d=json.load(open('$(SUMMARY_DIR)/perspective-summary.json')); \
g=d.get('geometry'); \
assert g and g.get('facets',0)>0, 'NOT an F6 render — geometry null or facets=0'; \
print('F6 OK: facets=%d' % g['facets'])"
	@test -s $@ || { echo "ERROR: $@ is empty or missing"; exit 1; }
	@echo "── renders: perspective.png PASSED ──────────────────────────────────────"

# ── sync-colors ───────────────────────────────────────────────────────────────
# Rewrite the COLOR_* managed block in params.scad from tokens.yaml.
sync-colors:
	@echo "── sync-colors: updating COLOR_* block in params.scad ───────────────────"
	$(PYTHON) $(SYNC_COLORS)
	@echo "── sync-colors: PASSED ──────────────────────────────────────────────────"

# ── sync-colors-check ─────────────────────────────────────────────────────────
# Verify COLOR_* block in params.scad matches tokens.yaml (exit 1 on mismatch).
sync-colors-check:
	@echo "── sync-colors-check: verifying COLOR_* block ───────────────────────────"
	$(PYTHON) $(SYNC_COLORS) --check
	@echo "── sync-colors-check: PASSED ────────────────────────────────────────────"

# ── check-estimated ───────────────────────────────────────────────────────────
# Assert every numeric dimension constant in params.scad carries // ESTIMATED.
# Guards against Phase 4 drift: no surveyed value may ship without its marker.
check-estimated:
	@echo "── check-estimated: ESTIMATED-marker gate ───────────────────────────────"
	$(PYTHON) scripts/check-estimated.py
	@echo "── check-estimated: PASSED ──────────────────────────────────────────────"

# ── verify ────────────────────────────────────────────────────────────────────
# Grep-gate suite validating key structural invariants (scoped — excludes models/lib).
verify: check-estimated
	@echo "── verify: include-not-use gate (ADR-001) ───────────────────────────────"
	@! grep -rnl --include='*.scad' -E 'use\s*<[^>]*params\.scad' . | grep -v 'models/lib' | grep -q .
	@echo "── verify: composable-shell gate (ADR-003) ──────────────────────────────"
	@grep -qE 'module wall_(north|south|east|west)' $(SHELL_SCAD)
	@! grep -q 'linear_extrude' $(SHELL_SCAD)
	@echo "── verify: Makefile F6 gate ─────────────────────────────────────────────"
	@! grep -q -- '--pre''view' Makefile
	@grep -q -- '--render' Makefile
	@grep -q 'Manifold' Makefile
	@echo "── verify: furniture module files exist ─────────────────────────────────"
	@test -f models/furniture/desk.scad
	@test -f models/furniture/alex-unit.scad
	@test -f models/furniture/maker-bench.scad
	@test -f models/furniture/shelving.scad
	@echo "── verify: overview.scad exists ─────────────────────────────────────────"
	@test -f models/overview.scad
	@grep -q 'module scene' models/overview.scad
	@echo "── verify: README has render embeds ─────────────────────────────────────"
	@grep -q 'renders/floor-plan.png' README.md
	@grep -q 'renders/perspective.png' README.md
	@echo "── verify: PASSED ───────────────────────────────────────────────────────"

# ── clean ─────────────────────────────────────────────────────────────────────
clean:
	@rm -f $(LABELS)
	@rm -rf $(SUMMARY_DIR)
	@echo "Removed generated artifacts."

# ── help ──────────────────────────────────────────────────────────────────────
help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "  validate           Lint tokens.yaml + assert exactly 8 Signal Path type keys"
	@echo "  labels             Generate design-system/labels/the-bench-labels.svg"
	@echo "  renders            Run OpenSCAD F6/Manifold renders (floor-plan + perspective PNGs)"
	@echo "  sync-colors        Rewrite COLOR_* managed block in params.scad from tokens.yaml"
	@echo "  sync-colors-check  Verify COLOR_* block in params.scad matches tokens.yaml"
	@echo "  check-estimated    Assert every numeric dimension in params.scad carries // ESTIMATED"
	@echo "  verify             Run all structural gates (check-estimated + grep-gates)"
	@echo "  clean              Remove generated artifacts"
	@echo "  help               Show this message"
