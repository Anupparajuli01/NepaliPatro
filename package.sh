#!/bin/bash

set -e
cd "$(dirname "$0")"

APP="NepaliPatro.app"
CONTENTS="$APP/Contents"

echo "Creating application bundle..."

mkdir -p "$CONTENTS/MacOS"
mkdir -p "$CONTENTS/Resources"

echo "Compiling Swift application..."


# Universal compilation: Apple Silicon + Intel

mkdir -p build/universal

SDK=$(xcrun --sdk macosx --show-sdk-path)

echo "Compiling for Apple Silicon..."

swiftc Sources/*.swift \
    -O \
    -sdk "$SDK" \
    -target arm64-apple-macos13.0 \
    -framework Cocoa \
    -framework ServiceManagement \
    -o build/universal/NepaliPatro-arm64

echo "Compiling for Intel..."

swiftc Sources/*.swift \
    -O \
    -sdk "$SDK" \
    -target x86_64-apple-macos13.0 \
    -framework Cocoa \
    -framework ServiceManagement \
    -o build/universal/NepaliPatro-x86_64

echo "Combining Universal executable..."

lipo -create \
    build/universal/NepaliPatro-arm64 \
    build/universal/NepaliPatro-x86_64 \
    -output NepaliPatro.app/Contents/MacOS/NepaliPatro

chmod +x NepaliPatro.app/Contents/MacOS/NepaliPatro

lipo -archs NepaliPatro.app/Contents/MacOS/NepaliPatro


echo "Copying calendar resources..."

cp Resources/bs_calendar.json "$CONTENTS/Resources/"
cp Resources/CALENDAR-*.txt "$CONTENTS/Resources/"

cat > "$CONTENTS/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
"http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>

    <key>CFBundleName</key>
    <string>NepaliPatro</string>

    <key>CFBundleDisplayName</key>
    <string>NepaliPatro</string>

    <key>CFBundleIdentifier</key>
    <string>np.com.aparajuli.NepaliPatro</string>

    <key>CFBundleExecutable</key>
    <string>NepaliPatro</string>

    <key>CFBundleIconFile</key>
    <string>AppIcon</string>

    <key>CFBundlePackageType</key>
    <string>APPL</string>

    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>

    <key>CFBundleVersion</key>
    <string>1</string>

    <key>LSUIElement</key>
    <true/>

    <key>NSHighResolutionCapable</key>
    <true/>

    <key>NSHumanReadableCopyright</key>
    <string>Copyright 2026 Anup Parajuli</string>

</dict>
</plist>
PLIST

cp Resources/AppIcon.icns "$CONTENTS/Resources/"

echo "Validating application metadata..."

plutil -lint "$CONTENTS/Info.plist"

echo "Signing application locally..."

codesign --force --sign - "$APP"

echo "Verifying signature..."

codesign --verify --verbose "$APP"

echo "Stopping previous application..."

pkill -x NepaliPatro 2>/dev/null || true

echo "Launching packaged application..."

open "$APP"

echo ""
echo "Packaging successful."
echo "Application: $(pwd)/$APP"
