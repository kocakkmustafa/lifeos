# Store Release Checklist

## Branding & Privacy
- App icon set updated (iOS/Android/macOS)
- Privacy & Data screen present in Settings
- Privacy Policy URL ready and linked

## Versioning
- Update `pubspec.yaml` version
- iOS version uses `FLUTTER_BUILD_NAME`/`FLUTTER_BUILD_NUMBER`
- Android versionName/versionCode updated (if not using Flutter defaults)

## Signing
- iOS: confirm signing team and provisioning in Xcode
- Android: confirm release keystore and Play App Signing

## Build Commands
- `flutter analyze`
- `flutter test`
- `flutter build apk` or `flutter build appbundle`
- `flutter build ios --release` (run on macOS)
- `flutter build macos --release`

## Smoke Test (5–10 minutes)
- Launch app, Home shows
- Quick Add works
- Analytics loads
- Export works (CSV/JSON)
- Sync toggle works (if enabled)
