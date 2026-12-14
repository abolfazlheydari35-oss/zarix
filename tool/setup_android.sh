#!/usr/bin/env bash
# Generates the Android host project with the installed Flutter version and
# applies ZARIX settings. Safe to run more than once.
set -euo pipefail
cd "$(dirname "$0")/.."
had_template_test=false
[ -f test/widget_test.dart ] && had_template_test=true
flutter create --platforms=android --org ir.zarix --project-name zarix .
$had_template_test || rm -f test/widget_test.dart
manifest=android/app/src/main/AndroidManifest.xml
grep -q 'android.permission.INTERNET' "$manifest" ||
  sed -i 's|<application|<uses-permission android:name="android.permission.INTERNET"/>\n    <application|' "$manifest"
sed -i 's|android:label="zarix"|android:label="ZARIX"|' "$manifest"
grep -q 'android:allowBackup' "$manifest" ||
  sed -i 's|<application|<application android:allowBackup="false"|' "$manifest"
cp -r tool/android_res/. android/app/src/main/res/
