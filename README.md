# smart_crash_diagnostics_kit

Offline-first Flutter crash & error diagnostics ring-buffer with **automatic API-key/PII scrubbing**, **breadcrumbs**, **`smart_review_feedback` integration**, and **Material 3 EN / বাংলা inspector UI** — zero Firebase Crashlytics bloat.

## Features

- **Offline Persistent Ring-Buffer**: Stores the latest 50 errors and 60 breadcrumbs in `SharedPreferences`.
- **Automatic Secret & PII Scrubbing (`SecretRedactor`)**: Redacts Bearer tokens, Gemini `AIza...` keys, `sk-...` keys, GitHub tokens, JWTs, and email addresses before anything hits disk or clipboard.
- **Global Error Hooks**: Chains safely onto `FlutterError.onError` and `PlatformDispatcher.instance.onError`.
- **Ready-Made EN + বাংলা UI**: Drop `DiagnosticsSettingsTile` into `SettingsScreen` for one-tap **Copy Debug Log** and **Clear Logs**.

## Install

```yaml
dependencies:
  smart_crash_diagnostics_kit:
    git:
      url: https://github.com/Keshab1997/smart_crash_diagnostics_kit.git
```

## Quick Start

```dart
final diagnostics = await CrashDiagnosticsController.init(
  appName: AppConfig.appName,
  appVersion: '1.0.0',
);

// Drop into SettingsScreen:
DiagnosticsSettingsTile(
  controller: diagnostics,
  strings: isBangla
      ? const DiagnosticsStrings.bn()
      : const DiagnosticsStrings.en(),
);
```

## License

MIT © Keshab Sarkar
