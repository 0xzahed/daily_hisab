# Daily Hisab - Personal Income & Expense Tracking

A Flutter mobile application for tracking daily income and expenses with offline-first support.

## ✨ Features

- ✅ Add, view, edit, and delete transactions (income/expense)
- ✅ Daily summary with total income, expenses, and balance
- ✅ Monthly reports with category-wise breakdown
- ✅ Offline-first storage using Hive database
- ✅ Clean Material Design UI
- ✅ Categories: Food, Transport, Rent, Bills, Shopping, Entertainment, Healthcare, Education, Others

## 🚀 Quick Start

### Run on Chrome (Web)
```bash
cd daily_hisab
flutter run -d chrome
```

### Run on Android Device

1. Enable USB Debugging on your phone
2. Connect via USB and accept the prompt
3. Run: `flutter devices` to verify
4. Run: `flutter run`

## 📱 Screens

1. **Home Screen** - Daily summary and recent transactions
2. **Add Transaction** - Form to add new income/expense
3. **Monthly Report** - View monthly summaries and category breakdown
4. **Transaction Details** - View and delete transactions

## 🛠️ Technology Stack

- Flutter 3.38.6
- Dart 3.10.7
- Hive (Local Storage)
- Provider (State Management)
- Material Design 3

## 📦 Build APK

```bash
flutter build apk --release
```

APK location: `build/app/outputs/flutter-apk/app-release.apk`

## 🔧 Troubleshooting

### Android device not detected?
```bash
adb kill-server && adb start-server
adb devices
```

### Build errors?
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

## 📄 License

Created for personal use and educational purposes.

---
Built with ❤️ using Flutter
