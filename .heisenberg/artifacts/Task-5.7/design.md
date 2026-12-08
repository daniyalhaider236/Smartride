# Task-5.7: rider no-show prediction and mitigation (documentation FR07)

New roadmap task (the documentation's FR07 had none). Blueprints: FR07-01..03, UC07, TC-07 (steps 1-4), NFR-02,
genesis 04 Q9-Q10.

## Model (FR07-01)
Calibrated binary classifier P(no-show), same toolkit as Task-5.3: logistic regression + Platt sigmoid exported as
JSON, evaluated in plain Python. Features exactly as documented:
lead_time_hours, cancellation_rate, past_no_shows, day_of_week (Mon..Sun as sin/cos), pickup hour (sin/cos),
rain_forecast, tenure_weeks.
- From real data: past no-shows (trip_members `no_show`), cancellation rate (share of the rider's past rides that
  ended skipped or cancelled), lead time (hours from the ride's last change to pickup), day and hour of pickup,
  tenure (weeks since the commute started).
- Rain: no weather source exists (a weather adapter would be a new external service: owner decision). Until then the
  feature is 0 and recorded as "unknown" on the risk row.
- Trained on seeded synthetic rider histories (no labelled history exists yet). The report gives the held-out split,
  5 fresh draws and the oracle, and a reliability diagram (TC-07 step 1), honestly, without tuning the data to pass.
- Fallback (UC07 exception): if the model file cannot be loaded, a rule-based risk
  (0.05 + 0.25 * cancellation_rate + 0.10 * min(past_no_shows, 3), capped at 0.95) is used and recorded as such.

## Mitigation (FR07-02, FR07-03)
- Table `ride_risks` (one row per ride): p_no_show, model, computed_at, reminder_sent_at, confirmed_at,
  standby_driver_id, standby_alerted_at.
- Nightly at 22:40 (with driver scoring, after the binding run): score every assigned ride of tomorrow.
- Worker pass every minute (`noshow_tick`):
  - P >= 0.65 and pickup within 60 minutes, reminder not yet sent -> high-priority push `noshow_reminder`
    ("Pickup at 07:30 - are you coming?"), opens the Rides tab where "I'm coming" confirms.
  - 15 minutes after the reminder with no confirmation -> pre-alert the nearest standby driver: an active driver
    whose route runs that day, other than the assigned one, nearest to the rider's pickup (geography distance),
    push `standby_alert`. Recorded on the risk row; taking the rider over is FR08 (reassignment, not built).
  - Confirmation within 15 minutes -> no standby alert (TC-07 step 4).
- `POST /api/v1/rides/{ride_id}/coming`: the rider confirms they are coming (closes the case).
- Outbox kinds `noshow_reminder` and `standby_alert` added (migration); sent through the Task-3.8 relay.

## Mobile
Rides tab: when a ride has an open reminder, its card shows "Are you coming? I'm coming" (calls the endpoint).
The ride list API returns `coming_check: true` for such rides.
