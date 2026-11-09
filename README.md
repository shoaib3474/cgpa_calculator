# GradePoint — CGPA Calculator

A minimal offline Flutter application for calculating semester GPA and cumulative CGPA.

## Included
- GPA calculation weighted by subject credit hours
- CGPA calculation weighted by semester credit hours
- Add/remove subjects
- Local semester history
- Editable grade-point scale
- Light and system dark theme support
- Basic input validation
- Calculation unit tests
- Store listing copy, privacy policy template, logo and three promotional mockups

## Requirements
- Flutter stable SDK (Dart 3.4+)
- Android SDK / Android Studio command-line tools
- Google Chrome (for web development)
- Android target API level required by Google Play at submission time

## Run locally
```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

For Android, connect a device with USB debugging enabled or start an Android
emulator, then run `flutter run -d <device-id>`. Accept Android SDK licenses
with `flutter doctor --android-licenses` when prompted by Flutter.

## Build release bundle
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

### Signing
A production release must be signed with a keystore owned and securely backed up by you. Configure `android/key.properties` and the release signing config in `android/app/build.gradle` before building. Never commit keystore files or passwords to source control. This archive intentionally does not contain a private signing key.

## Important before publishing
This is a starter release package, not a certification that Google Play will approve the app. You must:
1. Review the Android application ID (`com.innovexa.gradepoint`) and target SDK against current Play requirements.
3. Configure release signing.
4. Run tests and manually test on supported Android devices.
5. Replace the privacy policy placeholder contact email with an address you control and publish it at a public HTTPS URL.
6. Complete Play Console declarations accurately (Data safety, content rating, target audience, ads, app access).
7. Provide real screenshots captured from the running app.
8. Complete closed testing / production access requirements applicable to your developer account.

## Known limitations to review before production
- Local data uses SharedPreferences. It is suitable for small personal records but is not encrypted or backed up.
- Recalculating and saving a semester with the same name replaces the prior record with that name. Consider using a unique semester identifier in a later iteration.
- Changing grading scale does not retroactively recalculate saved semester GPAs.
- Grade scale currently supports editing existing grades; adding/removing grade labels is not included.
- The privacy policy is a template and must be reviewed and hosted by the publisher.
