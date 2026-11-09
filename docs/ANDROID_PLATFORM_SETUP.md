# Android platform

Android and web platform scaffolds are included. With Flutter and the Android
SDK installed, connect a device with USB debugging enabled or start an
emulator, then run:

```bash
flutter doctor --android-licenses
flutter devices
flutter run -d <android-device-id>
```

Use `flutter run -d chrome` to run the web version in Chrome. Android's
application ID is currently `com.innovexa.gradepoint`; verify it is unique to
your organization before publishing. The Flutter SDK supplies the compile and
target SDK versions, so review those against current Google Play requirements.
Release builds require your own securely backed-up keystore and release signing
configuration; the debug signing config is only for local development.
