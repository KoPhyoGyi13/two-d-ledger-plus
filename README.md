# 2D Ledger Plus

Offline customer ledger, voucher parsing, payment tracking, backup and Bluetooth receipt printing app for Android.

## Features

- Customer records
- Paste-message voucher parser
- Myanmar digit support
- Voucher history
- Number-based ledger totals
- Customer payments and balances
- JSON backup and restore
- CSV export
- PIN lock
- Myanmar and English UI
- Generic Bluetooth ESC/POS test printing
- Offline SQLite database

## Android requirements

- Android 8.0 or newer
- Minimum SDK: 23
- Target SDK: 36
- Bluetooth printer support depends on the printer's ESC/POS compatibility

## Development

```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run
```
