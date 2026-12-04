# Task-4.2 Design: Mobile Theme from Tokens

- **Generator:** `scripts/gen_flutter_tokens.py` turns `design-system/tokens.json` into `lib/core/theme/tokens.g.dart` (colours, type scale, spacing, radii, sizes, states, motion). Edit the JSON, then rerun.
- **Themes:** `AppTheme.rider()` (light) and `AppTheme.driverNight()` (dark), mapping tokens to Material 3 colour scheme, text, inputs, cards, app bar, navigation bar and snack bars. `AppColors.of(context)` exposes colours Material has no slot for (success, warning, women-only, SOS).
- **Font:** Plus Jakarta Sans variable font bundled under `assets/fonts` with its OFL licence (offline-safe; no runtime font download).
- **Components:** `AppButton` (primary, secondary, SOS) with default, hover, pressed scale 0.98, focus ring, disabled 40% and loading states, 54 dp height, semantics label; `AppCard`.
- **Rule:** no raw colours or sizes in widgets; only generated tokens.
- **Driver theme selection** happens with the role switch in Task-4.10.
