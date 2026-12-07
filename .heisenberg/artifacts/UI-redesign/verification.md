# UI redesign verification

| Check | Result |
|---|---|
| Backend `tests/test_delete_account.py`: rider deletion anonymises (uid, phone, name, inactive), old token rejected, rides and commute cancelled, seat freed, provider login removal requested | Passed |
| Same file: driver deletion cancels planned trips and returns riders' rides to `confirmed`; availability row deleted; plate REMOVED | Passed |
| Same file: deletion refused with 409 CONFLICT for driver and rider during a trip in progress | Passed |
| Full backend suite (`pytest -q`) | 70 passed |
| Contract 0.1.4 `deleteMe`; Dart client regenerated; `DELETE /api/v1/me` answers 401 without a token on the running server | Done / checked |
| `flutter analyze` | No issues |
| `flutter test` (all), including new `settings_page_test.dart` (appearance switch; delete disabled until DELETE typed) and `app_menu_test.dart` (rider and driver menus, Settings opens and closes the menu) | 34 passed |
| On phone (Galaxy A52, debug arm64, 2026-12-07): top bar with mark and menu button, rider home banner with city and 3D car, no bottom bar | Screenshot checked |
| On phone: dark appearance with driver mode on the Account page (owner was using it) | Screenshot checked; car fits inside the banner after the position fix |

Not verified on the phone: deleting a real account (not run on the owner's account), the side menu and Settings page
by screenshot (the owner was using the phone), the welcome screen (needs a signed-out session).
