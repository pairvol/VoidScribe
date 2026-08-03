PREFIX ?= $(HOME)/.local
BINDIR := $(PREFIX)/bin
APPDIR := $(PREFIX)/share/applications
ICONDIR := $(PREFIX)/share/icons/hicolor
DATADIR := $(PREFIX)/share/voidscribe
APPID := dev.pairvol.VoidScribe
ICON_SIZES := 16x16 24x24 32x32 48x48 64x64 96x96 128x128 256x256 512x512

.PHONY: all run install uninstall

all:
	@echo "VoidScribe is a GJS script; nothing to compile. Run 'make run' or 'make install'."

run:
	./bin/voidscribe

install:
	install -d $(BINDIR) $(APPDIR) $(DATADIR)
	install -m 0755 bin/voidscribe $(BINDIR)/voidscribe
	install -m 0644 data/$(APPID).desktop $(APPDIR)/$(APPID).desktop
	for size in $(ICON_SIZES); do \
		install -d $(ICONDIR)/$$size/apps; \
		install -m 0644 data/icons/hicolor/$$size/apps/$(APPID).png $(ICONDIR)/$$size/apps/$(APPID).png; \
	done
	# Vendored pandoc: extracted from the bundled tarball, never downloaded --
	# see vendor/pandoc/README.md. Keeps `make install` fully offline.
	tar -xzf vendor/pandoc/pandoc-linux-amd64.tar.gz -C $(DATADIR) --wildcards --strip-components=2 '*/bin/pandoc'
	chmod 0755 $(DATADIR)/pandoc
	update-desktop-database $(APPDIR) >/dev/null 2>&1 || true
	gtk-update-icon-cache -f -t $(ICONDIR) >/dev/null 2>&1 || true

uninstall:
	rm -f $(BINDIR)/voidscribe $(APPDIR)/$(APPID).desktop
	rm -rf $(DATADIR)
	for size in $(ICON_SIZES); do \
		rm -f $(ICONDIR)/$$size/apps/$(APPID).png; \
	done
	update-desktop-database $(APPDIR) >/dev/null 2>&1 || true
	gtk-update-icon-cache -f -t $(ICONDIR) >/dev/null 2>&1 || true
