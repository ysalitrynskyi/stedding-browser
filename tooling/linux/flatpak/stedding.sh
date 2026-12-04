#!/bin/bash
# Starts Stedding inside its Flatpak (tooling/linux/flatpak/dev.stedding.Stedding.yaml). The
# Chromium BaseApp's cobalt starts Chromium through zypak, its sandbox inside Flatpak, from the
# entry point in /app/etc/cobalt.ini; the rest is what the .deb's own wrapper sets.
CHROME_WRAPPER="$(readlink -f "$0")"
export CHROME_WRAPPER
# The desktop entry Chromium names as its own: the default-browser setting and the app's window
# grouping look for this file.
export CHROME_DESKTOP=dev.stedding.Stedding.desktop
export CHROME_VERSION_EXTRA=stable
export GNOME_DISABLE_CRASH_DIALOG=SET_BY_GOOGLE_CHROME
LIBGL_DRIVERS_PATH="/usr/lib/$(uname -m)-linux-gnu/GL/lib/dri"
export LIBGL_DRIVERS_PATH
exec cobalt "$@"
