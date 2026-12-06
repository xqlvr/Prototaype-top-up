# Nerofy — Prototype Top Up Game (DEMO)

Aplikasi Flutter Android (Material 3, Riverpod, GoRouter, SharedPreferences). **Semua pembayaran, supplier, dan top up adalah simulasi.** Tidak ada API berbayar, payment gateway, atau transaksi nyata.

## Persyaratan
Flutter stable (Dart >= 3.3), JDK 17, Android SDK.

## Menjalankan lokal
```bash
bash tools/setup_android.sh   # melengkapi Gradle wrapper & ikon (sekali saja)
flutter pub get
flutter run
```

## Build APK
```bash
flutter build apk --release   # hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Upload ke GitHub & unduh APK
1. Buat repository baru, ekstrak ZIP, lalu `git init && git add . && git commit -m "Nerofy" && git branch -M main`.
2. `git remote add origin <url-repo> && git push -u origin main`.
3. Buka tab **Actions** > workflow **Nerofy Android APK Builder** (atau jalankan manual via *Run workflow*).
4. Setelah selesai, unduh artifact **nerofy-release-apk** di bagian bawah halaman run.

Lihat juga APK_BUILD.md, PROJECT_STRUCTURE.md, FEATURES.md, DEMO_ACCOUNTS.md, CHANGELOG.md.
