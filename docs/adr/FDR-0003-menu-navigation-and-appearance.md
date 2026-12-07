# FDR-0003: Menu Navigation, Chosen Light/Dark Appearance and Illustrated Brand Surfaces

- **Status:** PROPOSED (drafted by the agent from the owner's request of 2026-12-07; the owner accepts it)
- **Archetype:** FDR
- **Date:** 2026-12-07
- **Amends:** FDR-0002, for theme assignment and navigation only. FDR-0002 token colours, typography, spacing,
  state discipline and the solid red SOS rule stay in force.

## 1. Context

FDR-0002 tied the theme to the role: riders always light, drivers always dark. Navigation was a bottom tab bar.
The owner found the app too plain and asked for (a) a menu button at the top right instead of the bottom bar,
(b) light and dark for everyone, chosen in Settings, (c) account deletion in Settings, and (d) stylised 3D vehicle
illustrations so the app looks like an established platform.

## 2. Decision

1. **Navigation.** Signed-in pages share one top bar: the SmartRide mark and wordmark on the left, a menu button
   on the right. It opens a side menu from the right with Home, Rides (Trips for drivers), Account and Settings,
   plus Sign out. Back returns to Home before leaving the app.
2. **Appearance.** Settings offers Light, Dark and Match phone, saved on the phone. The light palette is the
   former rider token set and the dark palette the former driver-night set; neither depends on the role.
   Driver primary actions keep their 72 dp height.
3. **Illustrated surfaces.** Each main page opens with a brand banner (teal gradient, a night-time city, a road
   and a stylised 3D car drawn in code). The welcome screen shows a larger city scene. Illustrations are
   CustomPainter drawings: no image files, no new packages, sharp at any density.
4. **Account deletion** lives in Settings, confirmed by typing DELETE. Its data handling (anonymisation) is the
   owner's decision on G-13, recorded in the UI-redesign task design note.

## 3. Consequences

- Drivers can no longer rely on a forced dark theme at night; they choose Dark or Match phone.
- Tokens are unchanged; only how they are assigned changes, so the generated `tokens.g.dart` is untouched.
- Painted illustrations cost a little CPU on first draw; they are static (no animation) outside the opening screen.
