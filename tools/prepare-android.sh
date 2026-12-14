#!/usr/bin/env bash
# Creates the Android project (if needed), applies ZARIX icon and splash, copies the web build.
set -euo pipefail
cd "$(dirname "$0")/.."
[ -d android ] || npx cap add android
res=android/app/src/main/res
rm -rf "$res"/mipmap-anydpi-v26 "$res"/drawable*/splash.png
for dir in resources/android/mipmap-*; do
  name=$(basename "$dir")
  cp "$dir/ic_launcher.png" "$res/$name/ic_launcher.png"
  cp "$dir/ic_launcher.png" "$res/$name/ic_launcher_round.png"
  cp "$dir/ic_launcher.png" "$res/$name/ic_launcher_foreground.png"
done
cat > "$res/drawable/splash.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"><solid android:color="#0B0A0C"/></shape>
XML
sed -i 's|android:allowBackup="true"|android:allowBackup="false"|' android/app/src/main/AndroidManifest.xml
npx cap sync android
