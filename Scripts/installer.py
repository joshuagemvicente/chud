# Layout of the installer window, read by dmgbuild (see `make installer`).
files = ["build/Chud.app"]
symlinks = {"Applications": "/Applications"}
icon = "Resources/AppIcon.icns"
background = "build/installer.png"  # installer@2x.png is picked up for Retina
window_rect = ((200, 120), (640, 422))
icon_size = 128
text_size = 13
icon_locations = {"Chud.app": (163, 195), "Applications": (477, 195)}
