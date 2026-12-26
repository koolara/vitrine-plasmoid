#!/usr/bin/env bash
# Renders the preview sheet with simulated readings in a real (frameless) window
# and screenshots that window with spectacle, glass effects included.
# Usage: ./dev/shoot.sh [output.png] [settle-seconds]
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
out="${1:-$here/../screenshots/preview.png}"
settle="${2:-3}"
log="${TMPDIR:-/tmp}/vitrine-preview.log"
focus_js="${TMPDIR:-/tmp}/vitrine-preview-focus.js"
tmp="${TMPDIR:-/tmp}/vitrine-shot-$$.png"
mkdir -p "$(dirname "$out")"

QT_FORCE_STDERR_LOGGING=1 qml6 "$here/preview.qml" -- mock >"$log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; rm -f "$tmp"' EXIT

# Ask KWin to focus the preview window, so spectacle's "active window" is the sheet.
focus_preview() {
    command -v qdbus6 >/dev/null 2>&1 || return 0
    cat >"$focus_js" <<'JS'
var list = workspace.windowList ? workspace.windowList() : workspace.clientList();
for (var i = 0; i < list.length; i++) {
    var w = list[i];
    if (w.caption === "Vitrine preview") {
        w.minimized = false;
        workspace.activeWindow = w;
    }
}
JS
    local id
    id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$focus_js" vitrinePreviewFocus 2>/dev/null || true)
    if [ -n "${id:-}" ]; then
        qdbus6 org.kde.KWin "/Scripting/Script$id" org.kde.kwin.Script.run >/dev/null 2>&1 || true
        sleep 0.35
        qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript vitrinePreviewFocus >/dev/null 2>&1 || true
    fi
}

# A screenshot of the whole screen is not the sheet; anything clearly narrower is.
looks_like_sheet() {
    python3 - "$1" <<'PY' 2>/dev/null || return 0
import sys
try:
    from PIL import Image
    w, h = Image.open(sys.argv[1]).size
except Exception:
    sys.exit(0)
sys.exit(0 if 800 < w < 2100 else 1)
PY
}

# Wait for the window to appear: retry until "active window" is the sheet.
ok=0
for attempt in 1 2 3 4 5 6 7 8; do
    sleep 1
    focus_preview
    sleep 0.6
    rm -f "$tmp"
    spectacle -b -n -a -o "$tmp" >/dev/null 2>&1 || true
    if [ -s "$tmp" ] && looks_like_sheet "$tmp"; then
        ok=1
        break
    fi
done
if [ "$ok" != "1" ]; then
    echo "shoot.sh: could not capture the preview window (is KWin/spectacle available?)" >&2
    exit 1
fi

# Let the mock readings settle and the meters finish their first animation.
sleep "$settle"
focus_preview
sleep 0.5
rm -f "$tmp"
spectacle -b -n -a -o "$tmp" >/dev/null 2>&1
if [ -s "$tmp" ] && looks_like_sheet "$tmp"; then
    mv "$tmp" "$out"
else
    echo "shoot.sh: final capture was not the preview window" >&2
    exit 1
fi
echo "saved $out"
