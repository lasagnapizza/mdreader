PREFIX ?= $(HOME)/.local
APP_ID = io.normal.MdReader
VERSION := $(shell sed -n 's/^VERSION = "\(.*\)"/\1/p' mdreader.py)
DIST = mdreader-$(VERSION)
PELE_VERSION = 1.13.0
DIST_FILES = mdreader.py $(APP_ID).desktop $(APP_ID).svg Makefile PKGBUILD README.md $(wildcard LICENSE) \
             vendor/pele.global.js vendor/pele.LICENSE
SOURCE_DATE_EPOCH ?= $(shell git log -1 --format=%ct 2>/dev/null || echo 0)

install:
	install -Dm755 mdreader.py $(DESTDIR)$(PREFIX)/bin/mdreader
	install -d $(DESTDIR)$(PREFIX)/share/applications
	sed 's,^Exec=mdreader ,Exec=$(PREFIX)/bin/mdreader ,' $(APP_ID).desktop > $(DESTDIR)$(PREFIX)/share/applications/$(APP_ID).desktop
	chmod 644 $(DESTDIR)$(PREFIX)/share/applications/$(APP_ID).desktop
	install -Dm644 $(APP_ID).svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/$(APP_ID).svg
	install -Dm644 vendor/pele.global.js $(DESTDIR)$(PREFIX)/share/mdreader/pele.global.js
	install -Dm644 vendor/pele.LICENSE $(DESTDIR)$(PREFIX)/share/licenses/mdreader/pele.LICENSE
	@if [ -z "$(DESTDIR)" ]; then update-desktop-database -q $(PREFIX)/share/applications || true; fi

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/mdreader
	rm -f $(DESTDIR)$(PREFIX)/share/applications/$(APP_ID).desktop
	rm -f $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/$(APP_ID).svg
	rm -f $(DESTDIR)$(PREFIX)/share/mdreader/pele.global.js $(DESTDIR)$(PREFIX)/share/licenses/mdreader/pele.LICENSE
	-rmdir $(DESTDIR)$(PREFIX)/share/mdreader $(DESTDIR)$(PREFIX)/share/licenses/mdreader 2>/dev/null

default:
	xdg-mime default $(APP_ID).desktop text/markdown text/x-markdown

check:
	ruff check mdreader.py tests
	python3 -m unittest discover -s tests -v
	desktop-file-validate $(APP_ID).desktop
	@grep -qx 'pkgver=$(VERSION)' PKGBUILD || { echo "PKGBUILD pkgver does not match VERSION $(VERSION)"; exit 1; }

dist:
	mkdir -p dist
	tar --create --sort=name --mtime=@$(SOURCE_DATE_EPOCH) --owner=0 --group=0 --numeric-owner \
	    --transform 's,^,$(DIST)/,' $(DIST_FILES) | gzip -n > dist/$(DIST).tar.gz

# Re-vendor Pele from npm; bump PELE_VERSION first.
update-pele:
	curl -fsSL https://registry.npmjs.org/pele/-/pele-$(PELE_VERSION).tgz | tar -xzO package/dist/pele.global.js > vendor/pele.global.js
	curl -fsSL https://registry.npmjs.org/pele/-/pele-$(PELE_VERSION).tgz | tar -xzO package/LICENSE > vendor/pele.LICENSE

.PHONY: install uninstall default check dist update-pele
