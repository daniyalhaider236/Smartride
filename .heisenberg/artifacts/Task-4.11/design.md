# Task-4.11 Driver route and availability screen

## Purpose
The driver sets start, destination, weekdays, morning and return departure windows and seats offered, and can pause
matching without losing the details (ADR-0006).

## Files
- `lib/features/availability/data/availability_repository.dart`: get (null on 404), save; `AvailabilityDraft.of`
  rebuilds a full input from the stored record so the pause switch can re-save it.
- `lib/features/availability/presentation/availability_form_screen.dart`, `driver_home_tab.dart`.
- Reuses the map picker and schedule fields from Task-4.4. Night theme comes from the shell (FDR-0002); the primary
  save button uses the 72 dp driver size.

## Rules mirrored from the API
Windows start before they end; the return window starts after the morning window; return is optional but both ends
together. Seats 1–4 on the client; the server caps them at the vehicle's seats and its message is shown.
