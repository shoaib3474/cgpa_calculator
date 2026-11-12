# GradePoint — CGPA Calculator

An offline Flutter application for calculating semester GPA and cumulative CGPA from student marks.

## Included
- GPA calculation from marks, total marks, and credit hours
- CGPA calculation weighted by semester credit hours
- Configurable percentage for a 4.0 GPA (for example 80%, 90%, or 95%)
- Add/remove subjects
- Local semester history
- Support for existing saved grade-based semester records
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

In debug mode, the app includes Device Preview controls for trying different
phone and tablet sizes, orientations, text scales, locales, and themes. The
preview is automatically disabled in release builds.

For Android, connect a device with USB debugging enabled or start an Android
emulator, then run `flutter run -d <device-id>`. Accept Android SDK licenses
with `flutter doctor --android-licenses` when prompted by Flutter.

## Build signed Android release

The Android release signing configuration uses `android/key.properties` and
`android/app/upload-keystore.jks`. Both are intentionally excluded from source
control. Keep secure backups of the keystore and its passwords; losing them
can prevent future app updates.

Build the Android App Bundle recommended for Google Play:
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

To build a signed APK instead:
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

Never commit keystore files or passwords to source control.

## Important before publishing
This is a starter release package, not a certification that Google Play will approve the app. You must:
1. Review the Android application ID (`com.innovexa.gradepoint`) and target SDK against current Play requirements.
2. Configure release signing.
3. Run tests and manually test on supported Android devices.
4. Replace the privacy policy placeholder contact email with an address you control and publish it at a public HTTPS URL.
5. Complete Play Console declarations accurately (Data safety, content rating, target audience, ads, app access).
6. Provide real screenshots captured from the running app.
7. Complete closed testing / production access requirements applicable to your developer account.

## Known limitations to review before production
- Local data uses SharedPreferences. It is suitable for small personal records but is not encrypted or backed up.
- Recalculating and saving a semester with the same name replaces the prior record with that name. Consider using a unique semester identifier in a later iteration.
- Changing the percentage cutoff applies to future GPA calculations; saved semester GPAs are not recalculated.
- Marks are converted proportionally to a 4.0 scale and capped at 4.0. Confirm this matches your university's intermediate-grade policy.
- The privacy policy is a template and must be reviewed and hosted by the publisher.
