#!/bin/bash
set -e

APP="Helium"
BUNDLE="build/${APP}.app"
ENTITLEMENTS="Sources/Helium/Resources/Helium.entitlements"

echo "▸ Building…"
swift build -c release 2>&1 | grep -v "^Build complete"

echo "▸ Packaging app bundle…"
rm -rf "$BUNDLE"
mkdir -p "$BUNDLE/Contents/MacOS"
mkdir -p "$BUNDLE/Contents/Resources"

cp ".build/release/$APP" "$BUNDLE/Contents/MacOS/"
cp "Sources/Helium/Resources/Info.plist" "$BUNDLE/Contents/"
cp "Sources/Helium/Resources/AppIcon.icns" "$BUNDLE/Contents/Resources/"

echo "▸ Signing…"
codesign --force --deep --sign "-" --entitlements "$ENTITLEMENTS" "$BUNDLE"

# Reset screen capture TCC so macOS re-prompts with the new binary
tccutil reset ScreenCapture com.helium.app 2>/dev/null || true

echo "✓ Done → $BUNDLE"
echo "  Run with:  open $BUNDLE"
echo ""
echo "  On first launch:"
echo "  • Open System Settings → Privacy & Security → Screen Recording → enable Helium"
echo "  • Click the sparkles ✦ menu bar icon → Settings to enter your OpenAI API key"
echo "  • Press  ⌃ Control + Space  to capture & analyze"
