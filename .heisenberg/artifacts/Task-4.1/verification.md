# Task-4.1 Verification

| Check | Result |
|---|---|
| `flutter analyze` | VERIFIED: no issues |
| `flutter test` (app starts on splash screen) | VERIFIED: 1 passed |
| `flutter build apk --debug` | VERIFIED: built `app-debug.apk` (148.6 MB, debug) in 51 minutes, mostly one-time downloads (Gradle, libraries, NDK 28.2, CMake 3.22.1) |
| Android licence status | VERIFIED in practice: NDK and CMake licences were accepted under the existing SDK licence during the build |
| Install and run on the phone (Samsung SM-A525F, Android 14) | VERIFIED 22:08: installed, launched, splash screen shown (screenshot taken over USB) |
| `google-services.json` ignored by Git | VERIFIED |

Notes: Gradle's own server was too slow (~6 KB/s); Gradle 9.1.0 "bin" was fetched in parallel from mirrors and verified against the official SHA-256 before use. The wrapper now uses the "bin" package.
