UV ?= uv
WATCOM_IMAGE ?= rebrew/watcom:10.5-win16
BORLAND_IMAGE ?= rebrew/borland:5.6-win32
LAN_DTS_SEEDS ?= 10
LAN_DTS_STEPS ?= 400
BUN ?= bun
ATLAS_DIR := tools/fsm-atlas
ATLAS_PORT ?= 8000

.PHONY: check generate forms docs docs-check metadata status status-measure status-graphics build win32 lan-dts launcher original holiuvbe compare coverage clean
.PHONY: atlas atlas-check atlas-serve c-check c-build c-callees c-convert

check:
	$(UV) sync --frozen
	$(UV) run --frozen ruff check tools launcher
	$(UV) run --frozen python -m pytest tools launcher
	$(UV) run --frozen python tools/gen_rebrew_functions.py --check
	$(UV) run --frozen python tools/gen_status.py --check
	$(UV) run --frozen python tools/gen_status_graphics.py --check
	$(UV) run --frozen python tools/gen_forms.py --check
	$(UV) run --frozen python tools/gen_forms.py --target english --check
	$(UV) run --frozen python tools/gen_forms.py --target erweitert --check
	$(UV) run --frozen python tools/gen_forms.py --target japan --check
	$(UV) run --frozen python tools/gen_docs_index.py --check

generate:
	$(UV) run --frozen python tools/gen_functions_json.py
	$(UV) run --frozen python tools/gen_forms.py --resource src/main/HOLIDAY.RES
	$(UV) run --frozen python tools/gen_pools.py
	$(UV) run --frozen python tools/gen_tables.py
	$(UV) run --frozen python tools/gen_data.py

forms:
	$(UV) run --frozen python tools/gen_forms.py
	$(UV) run --frozen python tools/gen_forms.py --target english
	$(UV) run --frozen python tools/gen_forms.py --target erweitert
	$(UV) run --frozen python tools/gen_forms.py --target japan

docs:
	$(UV) run --frozen python tools/gen_docs_index.py

docs-check:
	$(UV) run --frozen python tools/gen_docs_index.py --check

atlas:
	cd $(ATLAS_DIR) && $(BUN) install --frozen-lockfile
	cd $(ATLAS_DIR) && $(BUN) run build

atlas-check:
	cd $(ATLAS_DIR) && $(BUN) install --frozen-lockfile
	cd $(ATLAS_DIR) && $(BUN) test
	cd $(ATLAS_DIR) && $(BUN) run typecheck
	cd $(ATLAS_DIR) && $(BUN) run check

atlas-serve: atlas
	python3 -m http.server $(ATLAS_PORT) --bind 127.0.0.1 --directory $(ATLAS_DIR)/dist

metadata:
	$(UV) run --frozen python tools/gen_rebrew_functions.py

status:
	$(UV) run --frozen python tools/gen_status.py

status-graphics:
	$(UV) run --frozen python tools/gen_status_graphics.py

status-measure:
	$(UV) run --frozen python tools/gen_status.py --measure

build:
	./build.sh

win32:
	./build.sh $@

lan-dts:
	@mkdir -p .scratch && work=$$(mktemp -d ".scratch/lan-dts.XXXXXX"); \
	trap 'rm -rf -- "$$work"' EXIT; \
	cp src/plus/lan/LANCODE.PAS src/plus/lan/LANSTATE.PAS src/probes/lan/LANDTS.DPR "$$work/"; \
	docker run --rm -u "$$(id -u):$$(id -g)" -v "$$(pwd)/$$work:/work" -w /work \
		--entrypoint wine "$(BORLAND_IMAGE)" /opt/bcc56/BIN/DCC32.EXE -Q -B '-UZ:\opt\bcc56\LIB\Obj' '-\$$H-' '-\$$J+' '-\$$A-' '-\$$Z1' LANDTS.DPR && \
	docker run --rm -u "$$(id -u):$$(id -g)" -v "$$(pwd)/$$work:/work" -w /work \
		--entrypoint wine "$(BORLAND_IMAGE)" LANDTS.exe --seeds "$(LAN_DTS_SEEDS)" --steps "$(LAN_DTS_STEPS)" --verify-determinism

launcher:
	launcher/build.sh

original:
	$(UV) run --frozen python tools/export_original.py "$(or $(OUT),$(error Set OUT to a new directory))"

holiuvbe:
	$(UV) run --frozen python tools/build_holiuvbe.py --image "$(WATCOM_IMAGE)"

compare:
	$(UV) run --frozen rebrew binary ne-compare dist/HOLIDAY.EXE --window 16
	$(UV) run --frozen rebrew binary ne-compare dist/HOLIDAYE.EXE --target english --window 16
	$(UV) run --frozen rebrew binary ne-compare dist/HOLIDAYX.EXE --target erweitert --window 16
	$(UV) run --frozen rebrew binary ne-compare dist/HOLIDAYJ.EXE --target japan --window 16

c-check:
	$(UV) run --frozen pas2bcc-build --check $(UNITS)

c-build:
	$(UV) run --frozen pas2bcc-build

c-callees:
	$(UV) run --frozen pas2bcc-callees

c-convert:
	$(UV) run --frozen pas2bcc-convert $(UNITS)

coverage:
	$(UV) run --frozen python -m slipcover --source tools --omit 'tools/test_*' -m pytest

clean:
	rm -rf build bin output dist .scratch .rebrew .ruff_cache .pytest_cache
	for d in tools launcher; do if [ -d "$$d" ]; then find "$$d" -type d -name __pycache__ -prune -exec rm -rf {} +; fi; done
	rm -f src/main/HOLIDAY.RES src/main/HOLIDAYE.RES src/main/HOLIDAYX.RES
	rm -f src/main/DATAVAL.PAS src/main/POOLS.PAS src/main/TABLES.PAS src/main/GRAPHICS.PAS src/main/*.INC
