# Task-4.5 verification (2026-12-09)

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` (new `tracking_test.dart`: fixes uploaded in order with rising seq and invalid speed/heading dropped; service starts and stops with tracking; offline fixes stay queued and go later; a server refusal for a finished trip stops tracking and the service; a GPS problem starts no service; battery screen requests the exemption, shows it granted, and opens maker settings) | 66 passed |
| Settings test updated (new tile pushed "Delete my account" below the fold) | passes |
| `flutter build apk --debug` (manifest with location foreground service, Kotlin method channel) | Built |

Not verified: on the phone. The phone disconnected before install, so sharing with the screen locked, the
notification, the battery dialog and the maker settings link are still to be checked by hand during a real
trip.
