# Opening screen verification

| Check | Result |
|---|---|
| `test/routing_test.dart` new test: stays on opening screen until intro done, then routes by session | Passed |
| `test/widget_test.dart`: at 1 s the opening screen is showing and welcome is not; after `introDuration` (4 s) the welcome screen appears | Passed |
| `flutter test` (all) / `flutter analyze` after the 4 s change, new icon and full-width fix | 30 passed / no issues |
| On phone (Galaxy A52, debug arm64 build, 2026-12-06 13:08-13:14), screenshots at fixed times after launch | System splash: teal with the new S-road icon, no dark gap. Opening animation plays fully (route, pickups, M-F, wordmark, tagline), then fades to the Rides tab |
| Light strip on the right edge of the opening screen (also in the first build) | Found on phone: Scaffold gives its body loose constraints, so the gradient shrank to the tagline's width. Fixed with `SizedBox.expand`; rechecked on phone, edge pixel now teal |

Notes: in a debug build Flutter's first frame comes about 2-3 s after tap, so total time from tap to app is about 6-7 s; a release build starts much faster. Installing used 20 MB chunks pushed to the phone and `pm install`, because the USB link kept dropping during a single 200 MB transfer.
