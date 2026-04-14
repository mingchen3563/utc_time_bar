#!/bin/bash
set -euo pipefail

# Configuration
APP_NAME="UTCTimeBar"
SCHEME="UTCTimeBar"
PROJECT="UTCTimeBar.xcodeproj"
CONFIGURATION="Release"
VERSION=$(defaults read "$(pwd)/UTCTimeBar/Info.plist" CFBundleShortVersionString 2>/dev/null || echo "1.0")

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BUILD_DIR="${PROJECT_DIR}/build"
ARCHIVE_PATH="${BUILD_DIR}/${APP_NAME}.xcarchive"
APP_PATH="${BUILD_DIR}/${APP_NAME}.app"
DMG_NAME="${APP_NAME}-${VERSION}.dmg"
DMG_PATH="${BUILD_DIR}/${DMG_NAME}"
DMG_STAGING="${BUILD_DIR}/dmg-staging"

cd "$PROJECT_DIR"

echo "==> Cleaning previous build..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

echo "==> Building ${APP_NAME} (${CONFIGURATION}, v${VERSION})..."
xcodebuild \
    -project "$PROJECT" \
    -scheme "$SCHEME" \
    -configuration "$CONFIGURATION" \
    -archivePath "$ARCHIVE_PATH" \
    archive \
    CODE_SIGN_IDENTITY="-" \
    CODE_SIGNING_ALLOWED=NO \
    DEVELOPMENT_TEAM="" \
    2>&1 | tail -5

echo "==> Exporting app from archive..."
if [ -d "${ARCHIVE_PATH}/Products/Applications/${APP_NAME}.app" ]; then
    cp -R "${ARCHIVE_PATH}/Products/Applications/${APP_NAME}.app" "$APP_PATH"
elif [ -d "${ARCHIVE_PATH}/Products/usr/local/bin" ]; then
    echo "Error: Archive does not contain .app bundle"
    exit 1
fi

echo "==> Creating DMG..."
rm -rf "$DMG_STAGING"
mkdir -p "$DMG_STAGING"
cp -R "$APP_PATH" "$DMG_STAGING/"
ln -s /Applications "$DMG_STAGING/Applications"

hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$DMG_STAGING" \
    -ov \
    -format UDZO \
    "$DMG_PATH"

rm -rf "$DMG_STAGING"
rm -rf "$ARCHIVE_PATH"

echo ""
echo "==> Done!"
echo "    DMG: ${DMG_PATH}"
echo "    Size: $(du -h "$DMG_PATH" | cut -f1)"
echo ""
echo "==> To create a GitHub Release:"
echo "    gh release create v${VERSION} \"${DMG_PATH}\" --title \"v${VERSION}\" --notes \"Release v${VERSION}\""
