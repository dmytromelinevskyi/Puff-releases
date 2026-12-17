#!/bin/bash
# Installs (or reinstalls) the latest Fluff & Scruff into /Applications and opens it.
#   curl -fsSL https://raw.githubusercontent.com/dmytromelinevskyi/fluff-and-scruff-releases/main/install.sh | bash
set -euo pipefail

REPO="dmytromelinevskyi/fluff-and-scruff-releases"
APP="Fluff & Scruff.app"

echo "🐾 Fluff & Scruff…"
URL=$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" \
    | grep -o '"browser_download_url": *"[^"]*\.zip"' | head -1 | sed -E 's/.*"(https[^"]+)"/\1/')
if [ -z "$URL" ]; then
    echo "Release not found — check the internet connection and try again." >&2
    exit 1
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
curl -fL --progress-bar "$URL" -o "$TMP/app.zip"
ditto -x -k "$TMP/app.zip" "$TMP"
[ -d "$TMP/$APP" ] || { echo "No $APP in the release." >&2; exit 1; }

DEST="/Applications"
if [ ! -w "$DEST" ]; then
    DEST="$HOME/Applications"
    mkdir -p "$DEST"
fi

# The copy that is there quits first, by its name: versions up to 1.1.2 have another bundle ID.
pkill -x "Fluff & Scruff" >/dev/null 2>&1 || true
sleep 2
rm -rf "${DEST:?}/$APP"
ditto "$TMP/$APP" "$DEST/$APP"
xattr -dr com.apple.quarantine "$DEST/$APP" 2>/dev/null || true

open "$DEST/$APP"
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$DEST/$APP/Contents/Info.plist")
echo "✅ Fluff & Scruff $VERSION → $DEST"
echo "Пухлик готовий! · Fluff is ready!"
