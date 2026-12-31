# Donora Release Artifacts (`apk/`)

Generate the installable Android **APK** and Google Play Store **AAB** from `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test

# 1. Installable Android APK
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\donora-1.0.0.apk

# 2. Google Play Store App Bundle (AAB)
flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\donora-1.0.0.aab
```

## Google Play Store Submission Checklist
1. Place your `google-services.json` in `Source-Code/android/app/`.
2. Replace `YOUR_GOOGLE_MAPS_API_KEY` in `Source-Code/android/app/src/main/AndroidManifest.xml`.
3. Create an upload keystore (`keytool -genkey -v -keystore upload-keystore.jks ...`) and configure `android/key.properties` before uploading the `.aab` to Google Play Console.
4. Prepare Play Store listing assets: app icon (`512x512`), feature graphic (`1024x500`), phone & tablet screenshots, and privacy policy URL.
