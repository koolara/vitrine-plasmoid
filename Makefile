PLASMOID_ID := com.ivan.ftop
PACKAGE_DIR := package

.PHONY: install upgrade uninstall screenshot

install:
	kpackagetool6 --type Plasma/Applet --install $(PACKAGE_DIR) 2>/dev/null || \
		kpackagetool6 --type Plasma/Applet --upgrade $(PACKAGE_DIR)

upgrade:
	kpackagetool6 --type Plasma/Applet --upgrade $(PACKAGE_DIR)

uninstall:
	kpackagetool6 --type Plasma/Applet --uninstall $(PLASMOID_ID)

# Design sheet with simulated readings (glass effects included).
screenshot:
	./dev/shoot.sh screenshots/preview.png 4.8
