# Todo Desktop

A Flutter desktop TODO app (macOS supported) using Google Sheets as backend via Google Apps Script Web API.

Setup:

1. Install Flutter and enable macOS desktop support.
2. Replace `assets/config.json` -> `apiBaseUrl` with your Apps Script Web App URL.
3. Run `flutter pub get` in the project root (/tmp/workspace).
4. Run the app (macOS):

```bash
flutter run -d macos
```

Notes:
- This project uses a Clean Architecture skeleton (core, data, domain, presentation).
- Google Sheets integration is performed by `GoogleSheetsService` and expects an Apps Script endpoint with actions: `list`, `create`, `update`, `delete`.
- Localization uses ARB files (see `lib/localization`).
