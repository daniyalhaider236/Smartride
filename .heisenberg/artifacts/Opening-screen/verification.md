# Opening screen verification

| Check | Result |
|---|---|
| `test/routing_test.dart` new test: stays on opening screen until intro done, then routes by session | Passed |
| `test/widget_test.dart`: at 1 s the opening screen is showing and welcome is not; after `introDuration` (4 s) the welcome screen appears | Passed |
| `flutter test` (all) / `flutter analyze` after the 4 s change and new icon | 30 passed / no issues |
| `flutter build apk --debug` | Built |
| On phone, first build (2 s version) | Opening animation rendered correctly; found the default Flutter icon on the system splash and a dark gap, both fixed since |
Not verified yet: the 4 s build and the new icon on the phone (USB connection kept dropping; install pending).
