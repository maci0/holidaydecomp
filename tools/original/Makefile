UV ?= uv
WATCOM_IMAGE ?= rebrew/watcom:10.5-win16

.PHONY: build check forms holiuvbe clean

build:
	./build.sh main
	./build.sh english
	./build.sh erweitert
	./build.sh japan

check: build
	sha256sum -c SHA256SUMS

forms:
	$(UV) run --frozen python tools/gen_forms.py
	$(UV) run --frozen python tools/gen_forms.py --target english
	$(UV) run --frozen python tools/gen_forms.py --target erweitert
	$(UV) run --frozen python tools/gen_forms.py --target japan

holiuvbe:
	$(UV) run --frozen python tools/build_holiuvbe.py --image "$(WATCOM_IMAGE)"

clean:
	rm -rf build bin output dist .rebrew
	rm -f src/main/*.INC src/main/*.RES src/main/GRAPHICS.PAS
