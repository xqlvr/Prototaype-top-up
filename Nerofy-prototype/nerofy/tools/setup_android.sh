#!/usr/bin/env bash
# Melengkapi folder android/ (Gradle wrapper, build files, ikon) dengan versi Flutter yang terpasang.
# File Nerofy yang sudah ada (AndroidManifest, MainActivity) TIDAK ditimpa.
set -euo pipefail
if [ -f android/build.gradle ] || [ -f android/build.gradle.kts ]; then echo "Android scaffold sudah ada."; exit 0; fi
TMP="$(mktemp -d)"
flutter create --org com.nerofy --project-name nerofy --platforms=android "$TMP/scaffold"
cp -rn "$TMP/scaffold/android/." android/
rm -rf android/app/src/main/kotlin/com/nerofy/nerofy android/app/src/main/java/com/nerofy/nerofy
find android/app -maxdepth 1 -name 'build.gradle*' -exec sed -i 's/com\.nerofy\.nerofy/com.nerofy.app/g' {} +
echo "Scaffold Android siap (applicationId com.nerofy.app)."
