# FDR-0002: Mobile Hybrid Visual Design (Light Rider, Dark Driver Night Mode)

- **Status:** ACCEPTED
- **Archetype:** FDR
- **Date:** 2026-12-03
- **Decision Owner:** Project owner, who accepted the recommendation in a working session on 2026-12-03. Co-member and supervisor sign-off are not recorded.
- **Supersedes:** FDR-0001, for the **mobile app visual theme only**. FDR-0001 still governs the web admin portal.

---

## 1. Context and Problem Statement

Two frontend visual directions existed. FDR-0001 specifies a dark "Ethereal Glass" theme. The supplied Stitch designs (`stitch_smartride_mobile_app_ui_design/`) are light-only with teal and Inter. The mobile app needs one visual authority.

## 2. Decision Drivers

- Legibility outdoors for riders.
- Clear hierarchy and unmistakable safety actions.
- Low glare for drivers at night.
- Reasonable rendering cost on budget Android devices.
- One token source that two developers can maintain.

## 3. Considered Options

| # | Option | Pros | Cons |
|---|---|---|---|
| 1 | Platform primitive: default Flutter Material 3 theme | Least work, accessible defaults | No product identity |
| 2 | FDR-0001 dark glass everywhere | Already ratified, distinctive | Glare and glass effects risk outdoor legibility and performance |
| 3 | Stitch light-only | Screens already drawn, daylight oriented | No night mode; weak hierarchy in places; Inter conflicts with FDR-0001 |
| 4 | Hybrid: light teal riders, FDR-0001 discipline, dark driver night mode | Combines daylight legibility, safety hierarchy and night comfort | Two colour sets to build and verify |

## 4. Decision Outcome

Chosen: **Option 4, hybrid.**

- Option 1 rejected: no identity, and safety hierarchy would still need to be designed.
- Option 2 rejected for mobile: outdoor legibility and effect cost. These are design judgements, not measurements.
- Option 3 rejected as drawn: excludes the night mode drivers need.

### 4.1 What is locked

| Rule | Detail |
|---|---|
| Rider theme | Light, deep teal primary |
| Driver theme | Provides a dark night mode |
| Typeface | Plus Jakarta Sans |
| Effects | No glassmorphism or decorative glow in the mobile app |
| Hierarchy | One dominant action per screen; SOS in solid red and visually unmistakable |
| Tokens | `design-system/tokens.json` is the only source; no raw hex or arbitrary sizes in widgets (carried from FDR-0001) |
| States | default, hover, active, focus-visible, disabled, loading (carried) |
| Touch targets | At least 48 × 48 dp (carried) |

### 4.2 Initial token values

Taken from `docs/design-comparison/recommended_design.html`. To be encoded in Task-1.8.

| Token | Rider (light) | Driver night |
|---|---|---|
| canvas | `#f5f7f8` | `#0b0f19` |
| card | `#ffffff` | `#151c2b` |
| border | `#e4e7ec` | `#2a3447` |
| text | `#131a22` | `#f1f5f9` |
| text muted | `#475467` | `#a8b4c7` |
| primary | `#07546a` | `#34d399` |
| on primary | `#ffffff` | `#04130d` |
| success text / surface | `#067647` / `#ddf8e9` | `#6ee7b7` / `#10362c` |
| warning text / surface | `#93370d` / `#fef0c7` | `#fcd34d` / `#3b2c0a` |
| SOS / on SOS | `#d92d20` / `#ffffff` | `#d92d20` / `#ffffff` |
| women-only text / surface | `#6d28d9` / `#f1ebff` | not yet defined |

Radii: card 20, button 14, inner element 12, chip fully rounded. Primary button height 54.

Calculated contrast for the main text and button pairs is at least 4.5:1 (lowest checked: white on SOS red, 4.8:1). Borders, disabled states and map overlays are unchecked, and nothing has been tested on a device.

### 4.3 What this record does **not** decide

- **Stitch content.** US places, USD, miles, 911, bank cards, password and social login, QR boarding and other undocumented features are not adopted. Login remains governed by ADR-0001.
- **Features shown in the mockups.** The overnight timeline, SOS delivery status list, "on your usual route" label and number-plate treatment are design proposals, not requirements.
- **Brainstorm concepts** in `brainstorm_concepts.html`.
- **When driver night mode activates** (always, system setting, time of day or manual) and what the driver sees by day.
- **A rider dark mode or sunlight high-contrast mode.**

## 5. Consequences

- **Positive:** a single mobile visual authority; UI token work can proceed.
- **Negative:** two themes to maintain; Stitch screens need correction before use as references; mobile and web admin now differ visually.

## 6. 6-Month Reversibility Strategy

All colour, type, radius and spacing values live in tokens consumed through the Flutter theme. Changing direction means replacing token sets and the font asset, without changing feature logic or navigation.
