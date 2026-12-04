# ADR-0008: Mobile Maps with MapLibre and OpenStreetMap

- **Status:** ACCEPTED
- **Archetype:** ADR
- **Date:** 2026-12-03
- **Decision Owner:** Project owner, who stated the choice in a working session. Co-member and supervisor sign-off are not recorded.
- **Supersedes:** ADR-0003, for the **mobile map library only** (`google_maps_flutter`).

## 1. Context and Problem Statement
ADR-0003 names `google_maps_flutter` for the mobile app; ADR-0004 uses MapLibre for the web admin. The owner wants the application to avoid map charges.

## 2. Decision Drivers
No map charges; required map functions; one map stack across app and web.

## 3. Considered Options
| # | Option | Outcome |
|---|---|---|
| 1 | Platform primitive: no map, text addresses only | Rejected: tracking and pickup selection need a map |
| 2 | `google_maps_flutter` (ADR-0003) | Rejected: needs a billing account and key |
| 3 | MapLibre with OpenStreetMap-based tiles | **Chosen** |
| 4 | `flutter_map` with raster tiles | Not chosen: differs from the web admin stack |

## 4. Decision Outcome
The mobile app renders maps with MapLibre (planned Flutter package `maplibre_gl`) using OpenStreetMap-based tiles. The tile style address is configuration (`MAP_STYLE_URL`), behind an adapter.

## 5. Consequences
- **Positive:** open-source renderer; no Google Maps key for map display; same family as the web admin.
- **Negative:** a tile provider must be chosen and its free limits and attribution followed; the community OpenStreetMap tile servers are not meant to carry an application's traffic. Address detail around Lahore may differ from Google and needs checking.

## 6. Open Points (not decided here)
Tile provider; address search; route distance and polyline generation (profile names Google Directions); post-trip road snapping (AIDR-0003 names Google Roads); package version and licence check.

### Update 2026-12-04: tile provider for the prototype
The OpenFreeMap public instance (`https://tiles.openfreemap.org/styles/liberty`) is selected, at the owner's request to clear setup blockers. Checked that day: the style address responded, and openfreemap.org states there are no request limits, registration or API keys, and that commercial use is allowed; it offers no SLA. Map attribution must stay visible, and its Terms of Service should be read before release. Tile provider is therefore no longer an open point.

## 7. 6-Month Reversibility Strategy
Screens use a map adapter, so the renderer or tile provider can be replaced without changing ride logic.
