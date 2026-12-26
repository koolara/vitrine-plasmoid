#!/usr/bin/env bash
# Renders the preview sheet with simulated readings in a real (frameless) window
# and screenshots that window with spectacle, glass effects included.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
out="${1:-$here/../screenshots/preview.png}"
wait_s="${2:-4}"
mkdir -p "$(dirname "$out")"

QT_FORCE_STDERR_LOGGING=1 qml6 "$here/preview.qml" -- mock >/tmp/opencode/ftop-preview.log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT

sleep "$wait_s"
spectacle -b -n -a -o "$out"
kill "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true
echo "saved $out"
