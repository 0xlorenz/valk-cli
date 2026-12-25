vc ?= valk

test:
	$(vc) build ./tests --test --run
lint:
	$(vc) build ./src --lint --deny-warnings
example:
	$(vc) build ./example -o ./example/greet
	./example/greet --help
docs:
	$(vc) doc . -o docs/api.md --markdown --no-private
	$(vc) doc . -o docs/api-full.md --markdown --no-private --full
site-images:
	$(vc) build ./tools/site_gen --run
site-serve:
	python3 -m http.server 8000 --directory site

.PHONY: test lint example docs site-images site-serve
