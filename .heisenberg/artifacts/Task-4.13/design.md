# Task-4.13 Match result screens

## Purpose
Show the result of matching (ADR-0006 journey step 5): the rider sees who is driving them, the driver sees whom
to pick up and in what order.

## Files
- `lib/features/trips/data/trip_repository.dart`: upcoming trips for the active role; dev "run matching for the
  next 7 days" (H-5 demo trigger).
- `lib/features/trips/presentation/trip_cards.dart`: `RiderTripCard` (driver first name, colour and model, plate,
  own pickup time and place, co-rider count) and `DriverTripCard` (riders in pickup order with time and places).
- `lib/features/trips/presentation/driver_trips_tab.dart`: driver Trips tab grouped by day.
- `lib/features/trips/presentation/dev_matching_card.dart`: Account tab card, shown only in debug builds.
- Rider Home and Rides tab show the trip card under the day it belongs to; the day card says "Your driver is
  set" once assigned.

## Privacy
Only what the API returns (Task-3.10): first names, vehicle, places. No phone numbers.
