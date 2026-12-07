# UI redesign: menu navigation, light/dark appearance, account deletion, vehicle illustrations

Owner request 2026-12-07. Stacked on `feat/opening-screen`.

## Purpose
- Replace the bottom tab bar with a menu button at the top right that opens a side menu: Home, Rides (Trips for
  drivers), Account, Settings, Sign out.
- One appearance for everyone, chosen in Settings: Light, Dark or Match phone. Riders and drivers no longer get
  different themes (supersedes the role split in FDR-0002; drafted as FDR-0003, PROPOSED).
- Settings > Delete account. Owner chose anonymisation (G-13): personal details and the sign-in link are erased,
  upcoming rides, commute and planned trips are cancelled (a driver's riders return to matching), every session
  ends; past trips and safety records stay with the anonymous account. Refused while on a trip in progress.
- Make the app look like a finished platform: brand hero banners with stylised 3D vehicle illustrations, drawn in
  code (CustomPainter), so no image assets or new packages are needed.

## Files
- Backend: `services/accounts.py` `delete_account`; `api/v1/me.py` `DELETE /me`; identity port `delete_login`
  (Firebase `delete_user`, after commit, best effort); `tests/test_delete_account.py`.
- Contract 0.1.4: `deleteMe`, `AccountDeleted`. Dart client regenerated.
- Mobile: `core/theme/appearance.dart` (mode, stored in secure storage), `AppTheme.light()/dark()`,
  `core/widgets/vehicle_art.dart` (Car3D painter, hero banner, city scene), new shell with end drawer,
  `features/settings/settings_page.dart`, home/rides/trips/welcome headers use the banners.

## Invariants and risks
- Deletion runs in one transaction with row locks on the user, rides and trips (seat counts stay correct).
- Commute pickup/drop-off points stay (past rides reference the commute); their place names are cleared.
  Driver availability rows are deleted. Vehicle plates become "REMOVED".
- The Firebase login is removed after commit; if that fails the account is still unreachable because its
  `firebase_uid` no longer matches.
- SOS stays solid red in both appearances; driver primary buttons keep their 72 dp height.
