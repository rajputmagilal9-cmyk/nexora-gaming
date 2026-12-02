# Building the Android APK — NEXORA GAMING

> **Min SDK:** 23 (Android 6.0) · **Target SDK:** 34 (Android 14) · **Package:** `com.nexora.gaming`

---

## 0. One-time scaffolding

If you haven't already, materialize Flutter's generated scaffolding (Gradle
wrapper jar, etc.) — this only creates **missing** files:

```bash
cd nexora_gaming
flutter create . --platforms=android --org com.nexora.gaming --project-name nexora_gaming
flutter pub get
```

---

## 1. Debug APK (fastest, debug-signed)

```bash
flutter build apk --debug
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

Install on a connected device:

```bash
flutter install            # or:
adb install build/app/outputs/flutter-apk/app-debug.apk
```

## 2. Release APK (debug-signed, good for sharing)

`android/app/build.gradle` is already set to use the debug signing config for
release builds until you create a real keystore. So this just works:

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## 3. Signed release APK (production)

### a. Generate a keystore (once)

```bash
keytool -genkey -v -keystore ~/nexora-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias nexora
```

Save the passwords somewhere safe.

### b. Create `android/key.properties`

```properties
storePassword=*****
keyPassword=*****
keyAlias=nexora
storeFile=/Users/you/nexora-upload.jks
```

`key.properties` is gitignored. The `release` signing config in
`android/app/build.gradle` already reads it when present, so once the file
exists, release builds are automatically signed with it.

### c. Build

```bash
flutter build apk --release
```

### d. (Optional) App bundle for Play Store

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

---

## 4. Split per-ABI (smaller APKs)

```bash
flutter build apk --release --split-per-abi
```

Produces separate APKs for `arm64-v8a`, `armeabi-v7a`, `x86_64`.

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `google-services.json` missing | Only required when Firebase backend is enabled. See [FIREBASE_SETUP.md](FIREBASE_SETUP.md). In demo mode the build ignores it. |
| Gradle wrapper jar missing | Run `flutter create . --platforms=android` (step 0). |
| `minSdkVersion` errors from a plugin | Bump `minSdk` in `android/app/build.gradle` (currently 23). |
| `gal` / `image_picker` permission denied | The app requests `READ_MEDIA_IMAGES` at runtime; Android 13+ may prompt. Grant from Settings if denied. |
| Fonts look plain on first run | `google_fonts` fetches on first launch; ensure network, or bundle TTFs offline (see README → Fonts). |
