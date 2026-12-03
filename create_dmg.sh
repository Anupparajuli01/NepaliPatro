#!/bin/bash

set -e

cd "$(dirname "$0")"

APP_NAME="NepaliPatro"
VERSION="1.0.0"
OUTPUT="dist/${APP_NAME}-${VERSION}.dmg"

mkdir -p dist

if [ ! -d "${APP_NAME}.app" ]; then
    echo "Application not found. Run ./package.sh first."
    exit 1
fi

if ! command -v create-dmg >/dev/null 2>&1; then
    echo "Install create-dmg using Homebrew first."
    exit 1
fi

rm -f "$OUTPUT"

echo "Creating professional installer..."

create-dmg \
    --volname "NepaliPatro" \
    --volicon "Resources/AppIcon.icns" \
    --window-pos 200 120 \
    --window-size 660 420 \
    --icon-size 120 \
    --text-size 14 \
    --icon "NepaliPatro.app" 165 190 \
    --hide-extension "NepaliPatro.app" \
    --app-drop-link 495 190 \
    --no-internet-enable \
    "$OUTPUT" \
    "${APP_NAME}.app"

echo "Verifying installer..."

hdiutil verify "$OUTPUT"

echo ""
echo "Installer successfully created:"
echo "$(pwd)/$OUTPUT"

open -R "$OUTPUT"
