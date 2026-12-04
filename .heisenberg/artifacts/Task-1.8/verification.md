# Task-1.8 Verification

WCAG 2.2 contrast computed from the file (text needs 4.5:1, controls and focus 3:1):

| Theme | Pair | Ratio | Result |
|---|---|---|---|
| rider | text on canvas | 16.30 | pass (needs 4.5) |
| rider | text on card | 17.52 | pass (needs 4.5) |
| rider | text_muted on card | 7.69 | pass (needs 4.5) |
| rider | text_muted on canvas | 7.15 | pass (needs 4.5) |
| rider | on_primary on primary | 8.45 | pass (needs 4.5) |
| rider | on_sos on sos | 4.83 | pass (needs 4.5) |
| rider | success_text on success_surface | 5.06 | pass (needs 4.5) |
| rider | warning_text on warning_surface | 6.62 | pass (needs 4.5) |
| rider | primary on card | 8.45 | pass (needs 3) |
| rider | focus_ring on card | 8.45 | pass (needs 3) |
| rider | women_text on women_surface | 6.11 | pass (needs 4.5) |
| driver_night | text on canvas | 17.48 | pass (needs 4.5) |
| driver_night | text on card | 15.55 | pass (needs 4.5) |
| driver_night | text_muted on card | 8.13 | pass (needs 4.5) |
| driver_night | text_muted on canvas | 9.14 | pass (needs 4.5) |
| driver_night | on_primary on primary | 9.89 | pass (needs 4.5) |
| driver_night | on_sos on sos | 4.83 | pass (needs 4.5) |
| driver_night | success_text on success_surface | 8.69 | pass (needs 4.5) |
| driver_night | warning_text on warning_surface | 9.39 | pass (needs 4.5) |
| driver_night | primary on card | 8.86 | pass (needs 3) |
| driver_night | focus_ring on card | 8.86 | pass (needs 3) |

- JSON parses: VERIFIED.
- Not checked: borders and disabled states (decorative or exempt), map overlays, rendering on a device.
