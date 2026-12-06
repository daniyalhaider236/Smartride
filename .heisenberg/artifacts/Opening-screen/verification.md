# Opening screen verification

| Check | Result |
|---|---|
| `test/routing_test.dart` new test: stays on opening screen until intro done, then routes by session | Passed |
| `test/widget_test.dart`: at 1 s the opening screen is showing and welcome is not; after 2 s the welcome screen appears | Passed |
| `flutter test` (all) / `flutter analyze` | 30 passed / no issues |
Not verified yet: look and timing on the phone, and the Android 12 system splash colour (pending install).
