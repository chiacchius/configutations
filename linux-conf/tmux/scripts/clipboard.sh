#!/bin/sh
# Copies stdin to the system clipboard (tmux copy-command): Wayland → X11 → WSL.
# Over SSH / headless nothing is needed: tmux also sends OSC 52 (set-clipboard on).
if [ -n "$WAYLAND_DISPLAY" ] && command -v wl-copy >/dev/null 2>&1; then exec wl-copy
elif [ -n "$DISPLAY" ] && command -v xclip >/dev/null 2>&1; then exec xclip -in -selection clipboard
elif command -v clip.exe >/dev/null 2>&1; then exec clip.exe
else cat >/dev/null
fi
