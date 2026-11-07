# Flutter Issue #195744 Reproduction & Verification

Test and reproduction workspace for **[Issue #195744](https://github.com/flutter/flutter/issues/195744)**:
> **DraggableScrollableSheet with snap: '_hold == null' assertion when a touch lifts during the snap**

---

## 1. Automated On-Device Test (Integration Test)

To run the automated test directly on a connected physical device or booted simulator:

```bash
# List available device IDs:
flutter devices

# Run integration test on your device/simulator:
flutter test integration_test/app_test.dart -d <device_id>
```

Example on iOS Simulator:
```bash
flutter test integration_test/app_test.dart -d 2FE69841-9261-4E7C-B540-DCF2E4F465CC
```
*(Result: Builds and runs on the target device, performing the drag and tap sequence automatically, verifying no assertion is thrown.)*

---

## 2. Unit & Widget Tests

Run the full widget test suite locally:
```bash
flutter test test/widget_test.dart
```

Covers:
1. Modal bottom sheet with snap (`snap: true`).
2. Inline `DraggableScrollableSheet` with competing gesture recognizer.
3. Tapping interactive items (`ListTile` with `onTap`) during snap animation.

---

## 3. Manual Device Testing (`flutter run`)

Launch the interactive app on your device:
```bash
flutter run
```

### Steps:
1. Tap **"Open DraggableScrollableSheet Modal"**.
2. Notice the live sheet extent bar (`Sheet Size: XX%`).
3. Drag the sheet so it stops between snap sizes (e.g. around 45–50%) and release your finger (starts snapping).
4. While the sheet is visibly snapping, tap on any line item (`Line 3`, `Line 5`, etc.).
5. **Expected result**:
   - The item tap is recorded and a green confirmation SnackBar appears.
   - The status banner confirms: `All clear (No assertion thrown)`.
   - In debug mode, no `_hold == null` assertion occurs.
