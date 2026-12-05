# Task-4.4 Verification

| Check | Result |
|---|---|
| `flutter analyze` | VERIFIED: no issues |
| `flutter test` | VERIFIED: 20 passed (incl. commute input serialises to the contract shape; Lahore area and schedule helpers) |
| Debug APK builds with maplibre_gl on the JDK 17 toolchain | VERIFIED (after pinning the plugin's Java/Kotlin target to 17 in `android/build.gradle.kts`) |
| On device (SM-A525F): OpenStreetMap tiles load in the picker, pin selection and naming | VERIFIED (screenshot of the "Pickup point" map with "Lahore Cant") |
| On device: commute saved | VERIFIED in the database: Lahore Cant → University, Mon–Fri, 07:30 / 17:00, active |
| Change and Stop buttons on device | NOT CHECKED on device; covered by backend API tests |
