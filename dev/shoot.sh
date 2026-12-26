#!/usr/bin/env bash
# Renders the preview sheet with simulated readings in a real (frameless) window
# and screenshots that window with spectacle, glass effects included.
# Usage: ./dev/shoot.sh [output.png] [wait-seconds]
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
out="${1:-$here/../screenshots/preview.png}"
wait_s="${2:-4}"
log="${TMPDIR:-/tmp}/vitrine-preview.log"
focus_js="${TMPDIR:-/tmp}/vitrine-preview-focus.js"
mkdir -p "$(dirname "$out")"

QT_FORCE_STDERR_LOGGING=1 qml6 "$here/preview.qml" -- mock >"$log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT

sleep 2.6

# Ask KWin to focus the preview window, so spectacle's "active window" is the sheet.
if command -v qdbus6 >/dev/null 2>&1; then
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
    id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$focus_js" vitrinePreviewFocus 2>/dev/null || true)
    if [ -n "${id:-}" ]; then
        qdbus6 org.kde.KWin "/Scripting/Script$id" org.kde.kwin.Script.run >/dev/null 2>&1 || true
        sleep 0.4
        qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript vitrinePreviewFocus >/dev/null 2>&1 || true
    fi
fi

sleep "$wait_s"
spectacle -b -n -a -o "$out"
kill "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true
echo "saved $out"
