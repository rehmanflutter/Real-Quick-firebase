#!/bin/bash
# Clean and build debug APK (fixes "Invalid file" / AndroidManifest.xml not found in APK)
set -e
cd "$(dirname "$0")"
echo "Cleaning..."
flutter clean
rm -rf build android/app/build android/.gradle 2>/dev/null || true
echo "Getting dependencies..."
flutter pub get
echo "Building debug APK..."
flutter build apk --debug
echo "Done. APK: build/app/outputs/flutter-apk/app-debug.apk"
