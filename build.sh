#!/bin/bash
set -e

# Build the Swift executable
swift build -c release

# Create app bundle structure
APP_NAME="QuickScreenRecord"
APP_BUNDLE="${APP_NAME}.app"

mkdir -p "${APP_BUNDLE}/Contents/MacOS"
mkdir -p "${APP_BUNDLE}/Contents/Resources"

# Copy binary
cp .build/release/quick-screen-record "${APP_BUNDLE}/Contents/MacOS/"

# Create Info.plist
cat > "${APP_BUNDLE}/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>quick-screen-record</string>
    <key>CFBundleIdentifier</key>
    <string>com.quick-screen-record</string>
    <key>CFBundleName</key>
    <string>QuickScreenRecord</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>NSScreenCaptureDescription</key>
    <string>QuickScreenRecord needs to record your screen.</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

echo "Build complete: ${APP_BUNDLE}/Contents/MacOS/quick-screen-record"
echo ""
echo "Usage: ${APP_BUNDLE}/Contents/MacOS/quick-screen-record [output.mov]"
