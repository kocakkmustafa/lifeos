# Contributing to LifeOS

Thank you for your interest in contributing to LifeOS. This document outlines the development standards, branch strategy, and pull request process.

---

## Code Standards

### Architecture
- Follow Clean Architecture with strict layer isolation
- **Presentation -> Domain <- Data** dependency rule
- Each feature lives in its own folder under `lib/features/`
- Each feature must have its own `provider/` directory

### Dart/Flutter
- Run `flutter analyze` before every commit — zero warnings required
- Use `const` constructors wherever possible
- Use `ListView.builder` for all lists
- Widget files must not exceed 200 lines — extract sub-widgets if needed
- No magic numbers — use constants from `lib/core/constants/`
- All timestamps must be UTC
- Use `EdgeInsetsDirectional` for RTL support

### Code Generation
After modifying Drift, Freezed, JsonSerializable, or Hive model files:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### Security
- Never hardcode API keys or secrets in source code
- Use `envied` for environment variables with obfuscation
- Use `FlutterSecureStorage` for sensitive runtime data
- Wrap `print`/`debugPrint` with `kDebugMode` checks
- Use HTTPS exclusively — no HTTP endpoints

---

## Branch Strategy

| Branch | Purpose |
|--------|---------|
| `main` | Stable release builds |
| `dev` | Active development |
| `feature/*` | Individual features or phases |
| `fix/*` | Bug fixes |
| `refactor/*` | Refactoring work |

### Branch Naming
```
feature/V5-health-recovery
fix/V4-dashboard-overflow
refactor/V3-clean-providers
```

---

## Pull Request Process

1. **Create a feature branch** from `dev`
2. **Implement changes** following the architecture and code standards above
3. **Run checks locally:**
   ```bash
   flutter analyze
   flutter test
   ```
4. **Commit** using the conventional format:
   ```
   feat(V5-042): add hydration tracker widget
   fix(V4-015): resolve dashboard overflow on small screens
   refactor(V3): extract shared date picker component
   ```
5. **Open a PR** against `dev` with:
   - Clear title describing the change
   - Summary of what was changed and why
   - Link to related task ID from `TASKS_ALL.md`
   - Screenshots for UI changes
6. **Address review feedback** and ensure CI passes
7. **Merge** after approval

### PR Checklist
- [ ] `flutter analyze` passes with zero warnings
- [ ] `flutter test` passes
- [ ] No hardcoded secrets or API keys
- [ ] `.env` is in `.gitignore`
- [ ] New strings use localization (`AppLocalizations`)
- [ ] Widget files are under 200 lines
- [ ] Drift schema changes include a migration

---

## Reporting Issues

Use the GitHub issue templates for bug reports and feature requests. Include reproduction steps, expected behavior, and screenshots where applicable.

---

## License

By contributing to LifeOS, you agree that your contributions will be licensed under the MIT License.
