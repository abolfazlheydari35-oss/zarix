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

# Both debug and release APKs use the same persistent upload key so a new
# workflow build can update an already-installed ZARIX APK without uninstalling.
: "${ZARIX_KEYSTORE_BASE64:?Missing GitHub secret ZARIX_KEYSTORE_BASE64}"
: "${ZARIX_KEYSTORE_PASSWORD:?Missing GitHub secret ZARIX_KEYSTORE_PASSWORD}"
: "${ZARIX_KEY_ALIAS:?Missing GitHub secret ZARIX_KEY_ALIAS}"
: "${ZARIX_KEY_PASSWORD:?Missing GitHub secret ZARIX_KEY_PASSWORD}"
: "${RUNNER_TEMP:?RUNNER_TEMP is required in GitHub Actions}"

umask 077
keystore_path="$RUNNER_TEMP/zarix-upload.jks"
printf '%s' "$ZARIX_KEYSTORE_BASE64" | base64 --decode > "$keystore_path"
test -s "$keystore_path"
key_properties="$PWD/android/key.properties"
{
  printf 'storePassword=%s\n' "$ZARIX_KEYSTORE_PASSWORD"
  printf 'keyPassword=%s\n' "$ZARIX_KEY_PASSWORD"
  printf 'keyAlias=%s\n' "$ZARIX_KEY_ALIAS"
  printf 'storeFile=%s\n' "$keystore_path"
} > "$key_properties"
chmod 600 "$key_properties" "$keystore_path"

if [ -f android/app/build.gradle.kts ]; then
  cat >> android/app/build.gradle.kts <<'KOTLIN'

// ZARIX stable signing: values are generated from GitHub Actions secrets.
val zarixSigningProperties = Properties()
val zarixSigningPropertiesFile = rootProject.file("key.properties")
FileInputStream(zarixSigningPropertiesFile).use {
    zarixSigningProperties.load(it)
}
android {
    signingConfigs {
        create("zarixUpload") {
            keyAlias = zarixSigningProperties.getProperty("keyAlias")
            keyPassword = zarixSigningProperties.getProperty("keyPassword")
            storeFile = file(zarixSigningProperties.getProperty("storeFile"))
            storePassword = zarixSigningProperties.getProperty("storePassword")
        }
    }
    buildTypes {
        getByName("debug") {
            signingConfig = signingConfigs.getByName("zarixUpload")
        }
        getByName("release") {
            signingConfig = signingConfigs.getByName("zarixUpload")
        }
    }
}
KOTLIN
  # Kotlin imports must be at the top of the file.
  sed -i '1i import java.io.FileInputStream\nimport java.util.Properties' android/app/build.gradle.kts
elif [ -f android/app/build.gradle ]; then
  cat >> android/app/build.gradle <<'GROOVY'

// ZARIX stable signing: values are generated from GitHub Actions secrets.
def zarixSigningProperties = new Properties()
def zarixSigningPropertiesFile = rootProject.file('key.properties')
zarixSigningPropertiesFile.withInputStream { zarixSigningProperties.load(it) }
android {
    signingConfigs {
        zarixUpload {
            keyAlias zarixSigningProperties['keyAlias']
            keyPassword zarixSigningProperties['keyPassword']
            storeFile file(zarixSigningProperties['storeFile'])
            storePassword zarixSigningProperties['storePassword']
        }
    }
    buildTypes {
        debug {
            signingConfig signingConfigs.zarixUpload
        }
        release {
            signingConfig signingConfigs.zarixUpload
        }
    }
}
GROOVY
else
  echo "Could not find generated Android app Gradle file." >&2
  exit 1
fi
