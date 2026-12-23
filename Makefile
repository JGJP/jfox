VERSION = 162.0

URL = https://archive.mozilla.org/pub/firefox/releases/$(VERSION)/source/firefox-$(VERSION).source.tar.xz
TARBALL = build/firefox-$(VERSION).source.tar.xz
SRC = build/firefox-$(VERSION)
GNUPGHOME = $(CURDIR)/build/gnupg
APP = $(CURDIR)/$(SRC)/obj-jfox/dist/jfox.app

.PHONY: fetch dir bootstrap build run package clean

fetch: $(TARBALL)

$(TARBALL):
	mkdir -p build $(GNUPGHOME)
	chmod 700 $(GNUPGHOME)
	curl -fL -o $@.part $(URL)
	curl -fL -o $@.asc $(URL).asc
	gpg --homedir $(GNUPGHOME) --import keys/mozilla.asc
	gpg --homedir $(GNUPGHOME) --verify $@.asc $@.part
	gpgconf --homedir $(GNUPGHOME) --kill all
	mv $@.part $@

dir: $(TARBALL)
	rm -rf $(SRC)
	tar -xJf $(TARBALL) -C build
	scripts/prepare.sh $(SRC)

bootstrap:
	cd $(SRC) && ./mach --no-interactive bootstrap --application-choice browser

build:
	cd $(SRC) && ./mach build

run:
	open "$(APP)"

package:
	cd $(SRC) && ./mach package

clean:
	rm -rf build
