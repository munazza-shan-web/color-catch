# Color Catch

Color Catch is a lightweight offline game made for Flutter 3.47.7 and Dart 3.13.5 or later. The Android application ID is `com.infovasclient.mashaweer`.

## Open and run

Extract the ZIP, then open the `color_catch` folder containing `pubspec.yaml` in VS Code.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d edge
```

Move the tray with your mouse or finger. Catch matching shapes and avoid the rest. Missing a matching shape or catching the wrong one costs a life. The best score resets when the app closes or reloads.

## Android release

```powershell
flutter build apk --release
```

The APK is written to `build\app\outputs\flutter-apk\app-release.apk` on success. The Android build may need Gradle and other artifacts from the network on its first run. Without an upload key configured, the release APK uses Flutter's debug signing for local installation. For publishing, copy `android/key.properties.example` to `android/key.properties` and enter your upload keystore's absolute path and credentials. Use forward slashes in Windows paths. Keep your key and `key.properties` private.

Build a signed Play bundle with `flutter build appbundle --release` after configuring the upload key. See https://docs.flutter.dev/deployment/android#sign-the-app.

## Branding and policies

- `assets/branding/` contains the transparent PNG and SVG logos and the 1024×1024 icon. The PNG logo is used on the home screen.
- Android launcher and adaptive icons and web icons are included.
- `assets/legal/` contains the in-app legal copy. Standalone HTML versions are in `legal/`.
- The Contact Us page states that direct email support is unavailable. Add a real support method if you offer one.
