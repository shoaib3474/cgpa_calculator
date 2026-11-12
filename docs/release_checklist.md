# Release checklist

- [ ] Run `flutter pub get`
- [ ] Run `flutter analyze` and resolve all warnings/errors
- [ ] Run `flutter test`
- [ ] Test on physical Android devices and different screen sizes
- [ ] Verify grade scale against intended university rules
- [ ] Verify GPA/CGPA edge cases and rounding expectations
- [ ] Set unique application ID
- [ ] Set version/build number
- [ ] Set current Play-required target API
- [ ] Securely back up the upload keystore and its passwords
- [ ] Keep `android/key.properties` and `android/app/upload-keystore.jks` out of source control
- [ ] Build signed AAB
- [ ] Host privacy policy over HTTPS and replace placeholders
- [ ] Capture real app screenshots
- [ ] Create feature graphic and store icon
- [ ] Complete Play Console declarations accurately
- [ ] Complete applicable closed test and production access process
- [ ] Submit production release and respond to review feedback

Do not upload the supplied mockup images as screenshots if they do not accurately represent the final running app. Use them as design references/promotional concepts and capture actual screenshots after building.
