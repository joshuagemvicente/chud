# xcrun picks Xcode's Swift even when another one is first on PATH.
SWIFT = xcrun swift
APP = build/Chud.app
DMG = build/Chud.dmg

app:
	$(SWIFT) build -c release
	rm -rf "$(APP)"
	mkdir -p "$(APP)/Contents/MacOS" "$(APP)/Contents/Resources"
	cp Resources/Info.plist "$(APP)/Contents/"
	cp Resources/AppIcon.icns "$(APP)/Contents/Resources/"
	cp -R Resources/Icons "$(APP)/Contents/Resources/"
	cp .build/release/Chud "$(APP)/Contents/MacOS/"
	codesign --force --sign - "$(APP)"

# A disk image: open it and drag the app to Applications. Needs uv (brew install uv).
installer: app
	xcrun swiftc -parse-as-library -target arm64-apple-macos14.0 Scripts/MakeInstallerBackground.swift -o build/make-installer-background
	build/make-installer-background build
	rm -f "$(DMG)"
	uvx dmgbuild@2.0.0 -s Scripts/installer.py Chud "$(DMG)"

# Redraws Resources/AppIcon.icns from Scripts/MakeIcon.swift.
icon:
	mkdir -p build
	xcrun swiftc -parse-as-library -target arm64-apple-macos14.0 Scripts/MakeIcon.swift -o build/make-icon
	build/make-icon build/AppIcon.iconset
	iconutil -c icns build/AppIcon.iconset -o Resources/AppIcon.icns

run: app
	-pkill -x Chud
	open "$(APP)"

test:
	$(SWIFT) test

.PHONY: app icon installer run test
