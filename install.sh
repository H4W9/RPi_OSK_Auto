#!/bin/sh
# Install osk-auto for the current user:
#  - copies osk-auto to ~/.local/bin
#  - starts it at every login (~/.config/autostart/osk-auto.desktop)
#  - starts it right now
# Undo with: ./install.sh --remove
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
BIN="$HOME/.local/bin"
AUTO="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"
DESKTOP="$AUTO/osk-auto.desktop"

stop_running() {
    pkill -f "$BIN/osk-auto" 2>/dev/null || true
}

if [ "$1" = "--remove" ]; then
    stop_running
    rm -f "$BIN/osk-auto" "$DESKTOP"
    # back to the normal behaviour: the keyboard pops up by itself again
    gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true 2>/dev/null || true
    echo "osk-auto removed; the on-screen keyboard pops up by itself again."
    exit 0
fi

missing=""
for cmd in python3 gsettings busctl; do
    command -v "$cmd" >/dev/null 2>&1 || missing="$missing $cmd"
done
if [ -n "$missing" ]; then
    echo "Needs:$missing" >&2
    exit 1
fi
command -v squeekboard >/dev/null 2>&1 || \
    echo "Note: squeekboard (the on-screen keyboard) is not installed, so there is nothing to collapse yet."

mkdir -p "$BIN" "$AUTO"
install -m 755 "$HERE/osk-auto" "$BIN/osk-auto"
cat > "$DESKTOP" <<EOF
[Desktop Entry]
Type=Application
Name=On-screen keyboard auto
Comment=Keep the on-screen keyboard collapsed while a physical keyboard is connected
Exec=$BIN/osk-auto
Terminal=false
NoDisplay=true
EOF

stop_running
if command -v setsid >/dev/null 2>&1; then
    setsid nohup "$BIN/osk-auto" >/dev/null 2>&1 < /dev/null &
else
    nohup "$BIN/osk-auto" >/dev/null 2>&1 < /dev/null &
fi
sleep 1
echo "Installed: $BIN/osk-auto, started now and at every login."
"$BIN/osk-auto" --status
