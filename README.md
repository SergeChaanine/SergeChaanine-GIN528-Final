# PocketPantry

**Serge Chaanine  |  Student ID 201402339**

| Rule | Calculation | Result |
| --- | --- | --- |
| Soon threshold | Last digit 9 maps to 6 days | Expired below 0 days, Soon from 0 to 6 days, OK from 7 days |
| Sort order | Second-to-last digit 3 is odd | Name A-Z, ignoring case. Earlier expiry breaks ties. |
| Extra field | 2 + 0 + 1 + 4 + 0 + 2 + 3 + 3 + 9 = 24. The remainder of 24 divided by 3 is 0. | Price >= 0, displayed with two decimals in USD |

PocketPantry is an Android app for tracking pantry items and expiry dates. I chose Flutter because it lets me build all three screens in Dart and run them from VS Code on an Android Studio emulator. The app saves items as JSON on the device through SharedPreferences. The optional barcode lookup uses Open Food Facts.

## Run on Android

1. Install Flutter 3.50 or later and the Android SDK through Android Studio. Check the Android toolchain with `flutter doctor`.
2. Open **Device Manager** in Android Studio and start an Android virtual phone.
3. From the project folder, run the commands below. Use the Android device ID printed by `flutter devices` if it differs from `emulator-5554`.

   ```powershell
   flutter pub get
   flutter devices
   flutter run -d emulator-5554
   ```

With Flutter 3.50, the first Android build may download SDK Platforms 35 and 36, NDK 28.2.13676358, and CMake 3.22.1.

## Run checks

```powershell
flutter analyze
flutter test
```

The tests cover the four expiry boundaries, case-insensitive name sorting, the calendar-date tie-breaker, USD formatting, and barcode lookup responses.

## Rehearse on the emulator

- Open the empty list and try saving without a name or date and with a negative price. Check the messages next to each field.
- In Add item, select **Use barcode**. Look up barcode **3017624010701** and confirm that the app fills the name. Try the unknown barcode **0000000000000** and a lookup with networking disabled.
- Add Bread, Milk, and Rice in a different order. Use Edit to give Bread yesterday's expiry. Set Milk to today and Rice to seven days from today. Check that the list shows Expired, Soon, and OK in A-Z name order.
- Add another Milk with a different expiry to check the tie-breaker. Edit an item, cancel a deletion, then confirm it. Close and reopen PocketPantry to verify that the edit and deletion persist.

## Build the APK

```powershell
flutter build apk --release
```

The APK is at `build/app/outputs/flutter-apk/app-release.apk`. The release build uses debug signing for emulator and classroom installation.

## Screenshots

| Pantry list | Add manually | Use barcode |
| --- | --- | --- |
| <img src="docs/screenshots/pantry.png" alt="Pantry list with Expired, Soon, and OK items" width="210"> | <img src="docs/screenshots/add.png" alt="Add item form with Add manually selected" width="210"> | <img src="docs/screenshots/barcode.png" alt="Use barcode form showing Nutella filled in after lookup" width="210"> |

| Edit item | Item details |
| --- | --- |
| <img src="docs/screenshots/edit.png" alt="Edit item form with existing values" width="210"> | <img src="docs/screenshots/details.png" alt="Item details showing expiry, USD price, and barcode" width="210"> |

## One improvement

Add an optional local reminder when an item enters the six-day Soon window.
