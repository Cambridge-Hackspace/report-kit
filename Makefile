# Cambridge Hackspace report kit. `make check` before every commit.

TYPST ?= typst
QUARTO ?= quarto
# A Python with the packages in tests/requirements.txt (pinned: generated files
# are compared byte for byte). Without uv: make PY="python3 -I" after pip install -r.
PY ?= uv run --no-project -q --with-requirements tests/requirements.txt python -I
FONTS := _extensions/hackspace/fonts
TYPST_FLAGS := --root . --ignore-system-fonts --font-path $(FONTS)

.PHONY: help sync generate fonts check examples clean

help: ## List the targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-10s %s\n", $$1, $$2}'

sync: ## Copy hackspace.typ into both Quarto extensions
	cp hackspace.typ _extensions/hackspace/typst-template.typ
	cp hackspace.typ _extensions/hackspace-slides/typst-template.typ

generate: sync ## Rebuild fonts.scss, marks.scss and reference.pptx
	$(PY) tools/gen-scss.py
	QUARTO="$(QUARTO)" $(PY) tools/build-reference-pptx.py

fonts: ## Re-fetch the fonts from their pinned sources and cut the display face
	$(PY) tools/cut-fonts.py

check: ## Everything tests/check.sh checks
	TYPST="$(TYPST)" QUARTO="$(QUARTO)" PY="$(PY)" tests/check.sh

examples: ## Render every example into out/
	mkdir -p out
	$(TYPST) compile $(TYPST_FLAGS) examples/report.typ out/report.pdf
	$(TYPST) compile $(TYPST_FLAGS) examples/deck.typ out/deck.pdf
	$(QUARTO) render

clean: ## Remove rendered output
	rm -rf out examples/*.pdf examples/*.html examples/*.pptx examples/*_files examples/.quarto
