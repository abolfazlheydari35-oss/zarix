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
mkdir -p shots
shot() { adb exec-out screencap -p > "shots/$1.png"; }
shot home
read -r W H < <(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1 | tr 'x' ' ')
adb shell input swipe $((W * 8 / 10)) $((H * 25 / 100)) $((W * 2 / 10)) $((H * 25 / 100)) 250
sleep 12
shot home-swiped
dump

# Tap each tab at the position Android reports for it, and require the screen
# to actually change. Tabs are labelled "... برگه N از ۶" by Flutter.
screen() { adb shell cat /sdcard/ui.xml | grep -oE 'content-desc="[^"]+"'; }
previous=$(screen)
for tab in ۲ ۳ ۴ ۵ ۶ ۱; do
  bounds=$(adb shell cat /sdcard/ui.xml | tr '>' '\n' | grep "برگه $tab از ۶" |
    grep -oE 'bounds="[^"]+"' | head -1)
  read -r x1 y1 x2 y2 < <(echo "$bounds" | grep -oE '[0-9]+' | tr '\n' ' '; echo)
  adb shell input tap $(((x1 + x2) / 2)) $(((y1 + y2) / 2))
  sleep 6
  echo "--- tab $tab"; dump
  adb shell pidof "$pkg" >/dev/null
  current=$(screen)
  if [ "$current" = "$previous" ]; then
    echo "Tapping tab $tab did not change the screen." >&2
    exit 1
  fi
  previous=$current
  shot "tab-$tab"
done

if adb logcat -d | grep -E "FATAL EXCEPTION|E/flutter|Unhandled Exception"; then
  echo "The app logged an error." >&2
  exit 1
fi
adb install -r "$apk"
echo "Smoke test passed."
