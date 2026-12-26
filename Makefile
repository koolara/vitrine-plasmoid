PLASMOID_ID := io.github.koolara.vitrine
VERSION := 1.0.0
PACKAGE_DIR := package

.PHONY: install upgrade uninstall package screenshot

install:
	kpackagetool6 --type Plasma/Applet --install $(PACKAGE_DIR) 2>/dev/null || \
		kpackagetool6 --type Plasma/Applet --upgrade $(PACKAGE_DIR)

upgrade:
	kpackagetool6 --type Plasma/Applet --upgrade $(PACKAGE_DIR)

uninstall:
	kpackagetool6 --type Plasma/Applet --remove $(PLASMOID_ID) 2>/dev/null || \
		rm -rf "$$HOME/.local/share/plasma/plasmoids/$(PLASMOID_ID)"

# Builds the .plasmoid archive attached to a GitHub release.
package:
	mkdir -p dist
	rm -f dist/vitrine-$(VERSION).plasmoid
	python3 -c 'import os, zipfile; z = zipfile.ZipFile("dist/vitrine-$(VERSION).plasmoid", "w", zipfile.ZIP_DEFLATED); [z.write(os.path.join(r, f), os.path.relpath(os.path.join(r, f), "$(PACKAGE_DIR)")) for r, _, fs in os.walk("$(PACKAGE_DIR)") for f in sorted(fs)]; z.close()'

# Design sheet with simulated readings (glass effects included).
screenshot:
	./dev/shoot.sh screenshots/preview.png 4.2
