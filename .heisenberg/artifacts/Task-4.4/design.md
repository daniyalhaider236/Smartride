# Task-4.4 Rider weekly commute setup (map picker)

## Purpose
The rider sets where they are picked up, where they go, on which days and at what times (ADR-0006 journey step 3).

## Files
- `lib/core/widgets/location_picker.dart`: full-screen MapLibre map (OpenFreeMap style, ADR-0008) with a fixed centre
  pin; the person moves the map under the pin and names the place. No geocoding key, so names are typed.
  Rejects points outside Lahore (mirrors the backend service area).
- `lib/core/widgets/schedule_fields.dart`: weekday chips, time field, place field (shared with Task-4.11).
- `lib/features/commute/data/commute_repository.dart`: list, save (create or replace), cancel, rides, confirm/skip;
  `activeCommuteProvider`, `ridesProvider`.
- `lib/features/commute/presentation/commute_form_screen.dart`, `rider_home_tab.dart` (set-up prompt or commute card
  with Change and Stop).
- Dependency: `maplibre_gl` 0.28.1 (BSD-3-Clause, ADR-0008). `built_value` added as a dev dependency for tests.

## Decisions
- Sub-screens open with `Navigator.push` and the caller's theme, so session routing (`sessionRedirect`) is unchanged.
- Defaults: Mon–Fri, 07:30 pickup, 17:00 return (removable). Start date is today for a new commute; editing keeps
  the original start date.
- Client checks are for fast feedback only; the backend stays the authority (service area, 300 m, overlap).

## Risks
- Map tiles need internet on the phone; OSM attribution is shown by MapLibre's attribution button.
