#!/bin/bash
# Free disk space and run the app (fix "No space left on device")
# Run this in your terminal from the project root.

set -e
cd "$(dirname "$0")"

echo "=== 1. Flutter clean ==="
flutter clean

echo ""
echo "=== 2. Clear Flutter/Dart temp (where app.dill failed) ==="
# macOS temp is under /var/folders/.../T/
if [ -n "$TMPDIR" ]; then
  rm -rf "${TMPDIR}"flutter_tools.* 2>/dev/null || true
fi
find /var/folders -maxdepth 5 -type d -name 'flutter_tools.*' 2>/dev/null | xargs rm -rf 2>/dev/null || true
echo "Flutter temp cleared."

echo ""
echo "=== 3. Clearing Gradle caches (frees several GB) ==="
if [ -d "$HOME/.gradle/caches" ]; then
  rm -rf "$HOME/.gradle/caches"
  echo "Gradle caches cleared (next build will re-download)."
else
  echo "No .gradle/caches found."
fi

echo ""
echo "=== 4. Clearing project build dirs ==="
rm -rf build android/app/build android/.gradle .dart_tool/build
echo "Done."

echo ""
echo "=== 5. Optional: trim pub cache (keeps current packages) ==="
echo "Run 'dart pub cache clean' to free more. Skipping to save time."
echo ""

echo "=== 6. Get dependencies ==="
flutter pub get

echo ""
echo "=== 7. Run app ==="
flutter run
