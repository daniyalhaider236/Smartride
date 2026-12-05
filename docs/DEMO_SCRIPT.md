# SmartRide Prototype Demo Script (Phase F2, Task-5.6)

> Status: **rehearsed: two clean runs on 2026-12-05 (H-9)**. The owner rehearses it, approves the flow and the supervisor-facing
> wording. Times are about 8 minutes in total.

## 1. Before the audience arrives (about 5 minutes)

Run each command in its own PowerShell window from `D:\UBERMENSCH` and leave them open.

```powershell
.\scripts\dev\backend.ps1
```

```powershell
.\scripts\dev\phone-link.ps1
```

```powershell
.\scripts\dev\reset-demo.ps1
```

`reset-demo.ps1` puts the database into demo state: three Lahore corridors with demo drivers and riders, demo
people around your own commute and route, the coming week's rides and matching already run. Run it again any
time to start fresh; your account, commute and route are kept.

Optional, to show the nightly schedule running: `.\scripts\dev\worker.ps1` in a fourth window.

Checks:
- Phone connected by USB and unlocked; the SmartRide app opens and shows your name.
- Mobile data or Wi-Fi on (map tiles load from OpenFreeMap).
- The app is a debug build (the "Simulate driver" and "Run matching now" buttons exist only there).

## 2. The story (say this first, 30 seconds)

"Commuters in Lahore travel the same route every day. SmartRide sets up the commute once, asks each evening
only whether you are travelling tomorrow, matches riders to a driver going the same way overnight, and then
tracks the shared ride."

## 3. The journey on the phone

| # | Step | What to do | What the audience sees | ADR-0006 step |
|---|---|---|---|---|
| 1 | Log in | Open the app (already signed in by phone OTP). Mention Firebase test numbers. | Home with your name | Log in |
| 2 | Role | Account tab: show "Switch to driver mode"; stay in rider mode. | Same account can ride or drive | Choose role |
| 3 | Commute | Home tab: the commute card shows pickup, drop-off, weekdays and times. "Change" opens the form with the map pickers; back out without saving. | Lahore Cant → University, Mon–Fri | Set commute |
| 4 | Confirm or skip | Rides tab: each coming day with "Skip" and the 22:00 deadline. Skip a day that has no driver yet, then tap "I'll travel after all". | Silence means confirmed at 10 PM | Confirm |
| 5 | Match | Rides tab: the matched day shows the driver card: first name, car, plate, pickup time, co-riders. Explain the 22:15 run; Account tab "Run matching now" is the demo trigger. | Driver found | Match |
| 6 | Track | Tap "View trip", then "Simulate driver (dev)". | The car moves along the route; the banner changes to "Your driver is here", "On your way" | Track |
| 7 | Complete | Let it finish (about 90 s). | "You've arrived" summary with finish time | Complete |
| 8 | Driver side | Account tab: "Switch to driver mode". Trips tab: your own route with its demo riders in pickup order. Open a trip to show Start, per-rider buttons and Complete (do not start it unless time allows). | The driver's view of the same system | Driver view |

Say while the car moves: "Positions are saved in PostgreSQL and the app checks every three seconds. On the
real road the driver's phone sends GPS; for this demonstration a simulated driver follows the route so one
phone can show both sides."

## 4. If something goes wrong

| Symptom | Fix |
|---|---|
| App says it cannot reach SmartRide | The phone link window stopped: run `phone-link.ps1` again. Check the backend window is running. |
| No driver on any day | Run `reset-demo.ps1`, then pull down to refresh on the Rides tab. |
| Map is blank | Mobile data or Wi-Fi is off; tiles come from the internet. |
| Trip already completed from a rehearsal | Tap "Simulate driver (dev)" again: it resets the trip first. |
| "Simulate driver" button missing | The installed app is a release build; install the debug build. |

## 5. Honest limits to state if asked

- Matching is the prototype proximity matcher, not the genetic optimiser (ADR-0006).
- Live positions use PostgreSQL and polling instead of Redis and a WebSocket (ADR-0010, proposed).
- The driver's phone shares GPS only while the trip screen is open; background sharing is not built yet.
- Payments, SOS delivery, chat, rider verification and the web admin are deferred by ADR-0006.

## 6. Rehearsal record

| Run | Date | Result | Notes |
|---|---|---|---|
| 1 | 2026-12-05 evening | Clean | Owner ran it on the phone. Server log and database: skip then "I'll travel after all" on Tuesday; simulated trip with Bilal completed (46 positions, rider dropped off); driver side: owner started their own Monday trip, marked both demo riders arrived, on board, dropped off, and completed it; real GPS sent 3 fixes (phone was not moving; fixes are sent every 5 m). No app errors; three 401s were token renewals and a developer probe. |
| 2 | 2026-12-05 night | Clean | After `reset-demo.ps1` (18:12 UTC): Tuesday skip then "I'll travel after all" (ride ends confirmed); Wednesday to Friday stayed open (scheduled), confirming the ride-lock fix; simulated trip with Bilal completed (46 positions, rider dropped off); driver side: owner's Monday trip started, both riders arrived, on board, dropped off, completed. One 401 was an expired session, renewed and retried automatically. No server errors. |

Done when two runs in a row are clean (roadmap F2).
