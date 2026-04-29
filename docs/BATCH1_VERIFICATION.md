# Batch #1 verification checklist

After implementing Batch #1 (dead code, import boundaries, analyzer, go_router, assets), run the following.

## Commands

```bash
cd /path/to/lifeos
flutter pub get
flutter analyze
flutter test test/app/router_redirect_loop_test.dart
flutter test
```

## Release build smoke

Ensure the app compiles in release mode:

```bash
./scripts/release_build_smoke.sh
```

For iOS (no code signing): `BUILD_IOS=1 ./scripts/release_build_smoke.sh`

## Manual checks

- [ ] Open app → Home, Today, Settings; confirm no runtime errors.
- [ ] If applicable: run through onboarding once.
- [ ] Redirect-loop check passes: `flutter test test/app/router_redirect_loop_test.dart`.
- [ ] No presentation file in the fixed set (onboarding, home_launchpad, module_plan, debug_health_panel) imports `data/` or `core/database/` or `*_impl`.

## Navigation map

Path → screen mapping is in `lib/app/navigation_map.dart`. Static redirects are asserted loop-free by `test/app/router_redirect_loop_test.dart`.
