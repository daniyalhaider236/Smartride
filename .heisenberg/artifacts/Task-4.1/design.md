# Task-4.1 Design: Flutter Scaffold

- **Files:** `apps/mobile/` created by `flutter create` (Android and iOS), plus `lib/main.dart`, `lib/app/{app,router}.dart`, `lib/features/splash/presentation/splash_screen.dart`, `test/widget_test.dart`.
- **Identity:** application ID and namespace `com.smartride.app` to match the Firebase project; label "SmartRide"; Kotlin package moved to match.
- **Minimum Android:** API 26 (Android 8.0, Genesis Q2.17). Java 17 target.
- **Packages:** `flutter_riverpod` pinned to 2.6.1 (ADR-0003 says Riverpod 2.x; 3.x is newer but would amend the record), `go_router` ^18.1.5 (ADR-0007).
- **Structure:** feature-first (`lib/features/<feature>/{presentation,domain,data}`), shared code in `lib/core`, app wiring in `lib/app` (ADR-0003).
- **Firebase file:** copied to `android/app/google-services.json`, ignored by Git. The Google Services Gradle plugin is added with Firebase in Task-4.3.
- **Theme:** default Material for now; tokens come in Task-4.2.
