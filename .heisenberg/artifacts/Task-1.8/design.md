# Task-1.8 Design: Design Tokens

- **File:** `design-system/tokens.json`. **Source:** FDR-0002 §4.2 colours and radii; FDR-0001 rules carried over (six states, 48 dp, token-only styling).
- **Structure:** `color.rider` (light) and `color.driver_night`; `font`, `type` scale, `space`, `radius`, `size`, `border`, `state`, `motion`, `elevation`.
- **Added here (internal design, not in FDR-0002):** type scale, spacing scale, motion durations, focus ring, scrim and elevation values, driver primary button height 72.
- **Not defined:** women-only colours in driver night mode (FDR-0002 leaves them open); driver daytime theme (night-mode trigger is undecided).
- **Consumers:** Flutter theme (Task-4.2) generates Dart constants from this file; web admin later.
