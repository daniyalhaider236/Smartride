# Task-4.5 Background GPS service and OEM battery exemption (ADR-0003 §2.2)

## Purpose
Driver GPS was shared only while the live trip screen was open and the app in front. ADR-0003 requires
samples every 3 s with the app minimised or the screen locked, an Android foreground service with a sticky
notification (`flutter_foreground_task`), and an in-app gate for the battery-optimisation exemption with
links to manufacturer autostart settings.

## Design
- `features/tracking/driver_tracker.dart`: `DriverTracker`, one per app (Riverpod `Provider`, not
  auto-disposed). `start(tripId)` checks location service and permission, starts the keep-alive service,
  listens to fixes (`location`, high accuracy, 3 s, 5 m), queues samples with a rising `seq`, and flushes
  every 3 s through `TripRepository.uploadLocations`. Failed uploads stay queued (cap 500, oldest dropped).
  An upload refused with `INVALID_STATE_TRANSITION`, `FORBIDDEN` or `NOT_FOUND` (trip over or not ours)
  stops tracking. `stop()` cancels everything and stops the service. It exposes `lastFix`, `problem`,
  `tripId` as a `ChangeNotifier`. GPS and the service sit behind small interfaces (`FixSource`,
  `KeepAlive`) so tests drive it without plugins.
- `features/tracking/background_service.dart`: `ForegroundKeepAlive` wraps `flutter_foreground_task`:
  service type `location`, notification "Sharing your location with riders", idle task handler, wake lock.
  The service keeps the process (and the main isolate with the GPS stream and upload timer) running in the
  background and with the screen locked. Declared with `stopWithTask="true"`: if the driver swipes the app
  away, tracking ends with it rather than showing a notification for work that no longer happens.
- `features/tracking/battery_setup_screen.dart`: "Keep trip tracking reliable": notification permission,
  battery-optimisation exemption (`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`), and a button to the maker's
  autostart / battery page (method channel `smartride/device` in `MainActivity`, known Xiaomi, OPPO, Vivo,
  Huawei, Samsung, Infinix/Tecno pages, falling back to the app's settings). Shown before "Start trip" when
  the exemption is missing (once per app run, "Not now" allowed) and reachable from Settings.
- `live_trip_screen.dart` asks the tracker to start or stop instead of owning GPS; leaving the screen no
  longer stops sharing.

## Invariants and risks
- Only "while in use" location permission is needed: the service starts while the app is visible and has
  type `location`. No `ACCESS_BACKGROUND_LOCATION`.
- Sequence numbers keep rising for the tracker's device id, so server de-duplication still works.
- Some OEM builds still kill foreground services; the autostart link is the mitigation the ADR names.
- Not done: iOS background mode (Android-first per ADR-0003), surviving app swipe-away.
