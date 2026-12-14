#!/usr/bin/env bash
# Installs the release APK on the CI emulator, launches it, visits every tab
# and fails on a crash. A second install checks that an update is accepted.
set -euo pipefail
apk=build/app/outputs/flutter-apk/app-release.apk
pkg=ir.zarix.zarix

adb install "$apk"
adb logcat -c
adb shell am start -W -n "$pkg/.MainActivity"
sleep 40
adb shell pidof "$pkg"

dump() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null
  adb shell cat /sdcard/ui.xml | grep -oE 'content-desc="[^"]+"' | head -60 || true
}
echo "--- first screen"; dump

read -r width height < <(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1 | tr x ' ')
density=$(adb shell wm density | grep -oE '[0-9]+' | tail -1)
# Middle of the bottom navigation bar, above the system navigation bar.
y=$((height - 86 * density / 160))
for i in 0 1 2 3 4 5; do
  adb shell input tap $((width * (2 * i + 1) / 12)) "$y"
  sleep 4
  echo "--- tab $i"; dump
  adb shell pidof "$pkg" >/dev/null
done

if adb logcat -d | grep -E "FATAL EXCEPTION|E/flutter|Unhandled Exception"; then
  echo "The app logged an error." >&2
  exit 1
fi
adb install -r "$apk"
echo "Smoke test passed."
