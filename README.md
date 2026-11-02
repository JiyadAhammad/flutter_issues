# Flutter Issue #195744 Reproduction

Reproduction workspace for **[Issue #195744](https://github.com/flutter/flutter/issues/195744)**:
> **DraggableScrollableSheet with snap: '_hold == null' assertion when a touch lifts during the snap**

---

## Issue Summary

When `snap: true` is enabled on `DraggableScrollableSheet`, interrupting an in-progress snap animation by touching the sheet and lifting the finger without dragging triggers an assertion failure in debug mode:

```
'package:flutter/src/widgets/scrollable.dart': Failed assertion: line 908 pos 12: '_hold == null': is not true.
```

### Root Cause
1. When a finger touches the sheet while it's snapping, `ScrollPositionWithSingleContext.hold()` creates a `HoldScrollActivity` and passes `holdCancelCallback` (`_disposeHold`).
2. When the finger lifts without dragging, `ScrollableState._handleDragCancel()` is invoked and calls `_hold.cancel()`, which calls `position.goBallistic(0.0)`.
3. In `_DraggableScrollableSheetPosition.goBallistic()`:
   - Because `_shouldSnap()` is `true`, it bypasses `super.goBallistic(0.0)` and starts its own `AnimationController` for snapping.
   - It only invokes `_dragCancelCallback?.call()`, which clears `_drag`, but **never disposes or cancels the active `HoldScrollActivity`**.
4. Because the `HoldScrollActivity` was never replaced via `beginActivity` nor disposed, `_disposeHold()` does not run.
5. Control returns to `ScrollableState._handleDragCancel()`, where `assert(_hold == null)` fails immediately.

---

## How to Reproduce

### 1. Automated Tests

#### Option A: Run Verified Assertion Test
Verifies that the assertion error is thrown and caught when the gesture sequence runs:
```bash
flutter test test/widget_test.dart
```
*(Result: Passes, confirming that the bug reproduces and triggers `'_hold == null'` assertion)*

#### Option B: Run Failing Test
Runs the exact failing test from the issue description (`expect(tester.takeException(), isNull)`):
```bash
flutter test test/failing_repro_test.dart
```
*(Result: Fails with `_AssertionError: Failed assertion: line 908 pos 12: '_hold == null': is not true`)*

---

### 2. Interactive App (`flutter run`)

Run the app in debug mode on macOS, simulator, emulator, or connected device:
```bash
flutter run
```

1. Tap **"Open DraggableScrollableSheet Modal"**.
2. Drag the bottom sheet slightly up or down so it is between snap points (e.g., between 1/3 and 2/3), then release your finger. The sheet begins snapping.
3. While the sheet is snapping, quickly **tap** the sheet (touch down and touch up without dragging).
4. The assertion `_hold == null` will trigger in the console / debug overlay.
# flutter_issues
