# Build APK
Workflow: `.github/workflows/build-apk.yml` (push/PR ke main + manual).
Langkah CI: checkout, Java 17, Flutter stable, `tools/setup_android.sh` (melengkapi Gradle dengan versi Flutter terbaru tanpa menimpa file Nerofy dan menyetel applicationId `com.nerofy.app`), `pub get`, `analyze --no-fatal-infos`, `test`, `build apk --release`, upload artifact.
APK memakai debug signing bawaan Flutter (cukup untuk instal prototype). Tidak ada secret/signing key.
