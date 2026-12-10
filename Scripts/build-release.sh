#!/bin/sh
# Builds a universal (Apple silicon + Intel) release of Just a Display and zips it.
# Usage: Scripts/build-release.sh   ->   build/Just-a-Display-<version>.zip
set -eu
cd "$(dirname "$0")/.."

BUILD_DIR="build"
APP="$BUILD_DIR/DerivedData/Build/Products/Release/Just a Display.app"

xcodebuild \
    -project "Just a Display.xcodeproj" \
    -scheme "Just a Display" \
    -configuration Release \
    -destination "generic/platform=macOS" \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
    clean build

VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$APP/Contents/Info.plist")
ZIP="$BUILD_DIR/Just-a-Display-$VERSION.zip"
rm -f "$ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"

echo "Architectures: $(lipo -archs "$APP/Contents/MacOS/Just a Display")"
echo "Entitlements:"
codesign -d --entitlements - "$APP" 2>/dev/null | grep "\[Key\]"
echo "Created $ZIP"
