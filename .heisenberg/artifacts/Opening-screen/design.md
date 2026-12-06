# Opening screen (owner request, 2026-12-06)

## Purpose
A SmartRide opening screen, shown for 4 seconds (owner raised it from 2 s on 2026-12-06), then a fade to the first main screen. Original design built from
the app's own idea, not copied from another app: a route draws from home to work, riders appear along it, a car
collects them (its three seat pips fill), Monday to Friday light up (the commute repeats), then the wordmark
"SmartRide" and the line "Same route. Shared seats. Every day."

## Files
- `lib/features/splash/presentation/splash_screen.dart`: animation (one 1.8 s controller, CustomPainter),
  `introDuration` (4 s; the animation plays over 3.3 s, then holds) and `introDoneProvider`; keeps the retry when the server is unreachable, and a spinner
  only if the session is still loading after the 4 s.
- `lib/app/router.dart`: `sessionRedirect(..., introDone)` keeps everyone on the opening screen until it has
  finished; router refreshes on session or intro change; main screens fade in (450 ms).
- Android launch background and Android 12+ system splash set to SmartRide teal (`#07546A`), light and dark, so
  there is no white flash before Flutter draws.

## Design rules
Colours only from FDR-0002 tokens (rider teal, driver mint as accent, white); Plus Jakarta Sans; semantics label
describes the animation for screen readers. No new packages, no image assets.

## Launch polish (2026-12-06)

- Android: the app theme's window background is the launch teal, so there is no dark gap before Flutter draws.
- New adaptive launcher icon (`mipmap-anydpi-v26/ic_launcher.xml`, `drawable/ic_launcher_foreground.xml`): a bold
  "S" drawn as a road with a lane line, a mint pickup pin at its start, on SmartRide teal. The owner rejected the
  first icon (route and flag). Android 12+ shows it on the system splash too. Older Android (below 8) still uses the
  default PNG icons.
