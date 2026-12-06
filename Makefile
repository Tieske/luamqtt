ROCK_NAME = luamqttt
ROCKSPEC := $(wildcard *-scm-*.rockspec)

DEV_ROCKS = busted luacheck ldoc luacov copas luasec lualogging ansicolors

BUSTED =

.PHONY: luarocks install uninstall deps dev test testinst lint doc docs clean clean_doc clean_luarocks clean_luacov

luarocks:
	@luarocks --version > /dev/null

install: luarocks
	luarocks make

uninstall: luarocks
	@luarocks remove $(ROCK_NAME) --force 2>/dev/null || true

deps: luarocks
	luarocks install $(ROCKSPEC) --deps-only

dev: deps
	@for rock in $(DEV_ROCKS); do \
		luarocks list --porcelain $$rock | grep -q . || luarocks install $$rock; \
	done

test: dev
	busted $(BUSTED)

testinst: dev uninstall install
	busted --lpath="" --cpath="" $(BUSTED)

lint: dev
	@for i in $$(find . -type f -name "*.rockspec"); do echo $$i; luarocks lint $$i || exit 1; done
	luacheck .

doc: clean_doc
	mkdir -p ./docs
	ldoc . --date=""

docs: doc

clean: clean_luacov clean_luarocks clean_doc

clean_doc:
	git checkout docs

clean_luarocks:
	$(RM) *.rock

clean_luacov:
	$(RM) luacov.report.out luacov.stats.out
