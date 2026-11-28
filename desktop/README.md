# Rakiza ERP, offline desktop (Windows)

Flutter desktop app with a local SQLite database. No internet, no server, no account.

- Arabic (RTL) and English, light and dark.
- Modules: production, inventory, purchasing, sales and invoices, quality, maintenance (OEE), HR, dashboard, reports, global search.
- First run: choose empty data or demo data. Settings, "Clear data and start using" replaces demo data with a clean system.
- Data protection and export: see [DATA_SAFETY.md](DATA_SAFETY.md).

## Build
GitHub Actions builds the Windows app on every push to `desktop/` (`.github/workflows/desktop-windows.yml`). Push a tag like `desktop-v1.0.0` to publish a release with `RakizaERP-Setup.exe` and a portable zip.

Local build on Windows with Flutter installed:
```
cd desktop
flutter create --platforms=windows --project-name rakiza_erp .
flutter pub get
flutter build windows --release
```

## Electron
Not used. Flutter builds a native `.exe` for Windows already, so wrapping it in Electron would only add size and a second runtime.

## Command line flags (used by CI)
`--selftest`, `--shot=out.png`, `--data-dir=DIR`, `--lang=ar|en`, `--theme=light|dark`, `--route=dashboard|production|...`, `--demo`.
