---
name: SmartRide Light Mobile
colors:
  surface: '#f8fafb'
  surface-dim: '#d8dadb'
  surface-bright: '#f8fafb'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f4f5'
  surface-container: '#eceeef'
  surface-container-high: '#e6e8e9'
  surface-container-highest: '#e1e3e4'
  on-surface: '#191c1d'
  on-surface-variant: '#40484c'
  inverse-surface: '#2e3132'
  inverse-on-surface: '#eff1f2'
  outline: '#70787d'
  outline-variant: '#c0c8cc'
  surface-tint: '#24667c'
  primary: '#003c4d'
  on-primary: '#ffffff'
  primary-container: '#07546a'
  on-primary-container: '#8bc7e0'
  inverse-primary: '#93cfe9'
  secondary: '#006879'
  on-secondary: '#ffffff'
  secondary-container: '#99e9fd'
  on-secondary-container: '#006b7c'
  tertiary: '#243b31'
  on-tertiary: '#ffffff'
  tertiary-container: '#3b5247'
  on-tertiary-container: '#aac4b6'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#baeaff'
  primary-fixed-dim: '#93cfe9'
  on-primary-fixed: '#001f29'
  on-primary-fixed-variant: '#004d62'
  secondary-fixed: '#a9edff'
  secondary-fixed-dim: '#82d2e6'
  on-secondary-fixed: '#001f26'
  on-secondary-fixed-variant: '#004e5c'
  tertiary-fixed: '#cee9da'
  tertiary-fixed-dim: '#b2cdbe'
  on-tertiary-fixed: '#082017'
  on-tertiary-fixed-variant: '#344c41'
  background: '#f8fafb'
  on-background: '#191c1d'
  surface-variant: '#e1e3e4'
typography:
  headline-lg:
    fontFamily: Inter
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 32px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 30px
    letterSpacing: -0.015em
  section-title:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: -0.01em
  card-title:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 22px
    letterSpacing: -0.005em
  body-default:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-medium:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
  caption:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
  label-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.01em
  action-btn:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1.25rem
  margin-mobile: 1.25rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.25rem
  space-xl: 1.5rem
---

## Brand & Style

This design system is tailored for university students, faculty, and corporate commuters who rely on structured, daily recurring commutes and ad-hoc campus-to-office travel. The visual language conveys punctuality, safety, academic focus, and effortless modern transit. 

The aesthetic is Modern Corporate-Minimalist optimized for handheld mobile contexts. It relies on pristine, bright surfaces, high-contrast legibility in bright daylight, and calming deep teal tones that substitute for traditional loud taxi yellows or aggressive neon rideshare motifs. Elements prioritize high touch precision, rapid spatial scanning, and clear visual cues for schedules, routes, driver confirmations, and safety triggers. Dark mode is intentionally excluded to guarantee consistent high-visibility rendering outdoors and across sunlight-drenched transit hubs.

## Colors

The palette operates under a strict light-only hierarchy, balancing deep authoritative teals with soft mint affirmations and crisp utilitarian neutrals:

- **Primary Teal (`#07546A`)**: Anchor brand color used for dominant interactive calls to action, selected active states, transit routes, and core headers.
- **Secondary Teal (`#0B7183`)**: Mid-tone accent used for auxiliary buttons, segmented control highlights, badge borders, and progressive interactive states.
- **Mint Highlight (`#DDF8E9`)**: High-visibility tint used for active chip backgrounds, route completion alerts, pass confirmations, and contextual pill badges. Paired with dark teal text for optimal contrast.
- **Background (`#F5F7F8`)**: Primary canvas color providing a soft, non-glare foundation across screens.
- **Card Background (`#FFFFFF`)**: Pure elevated surface tone for content containers, sheets, and popovers.
- **Text Tiers**:
  - Primary Text: `#20262D` (Deep slate-black for effortless outdoor legibility).
  - Secondary Text: `#667085` (Neutral slate for metadata, sub-labels, and timestamps).
  - Placeholder / Disabled Text: `#98A2B3` (Subtle boundary guidance).
- **Structural Neutral**: Border tone `#E4E7EC` used for hairline card outlines, dividers, and unselected fields. Input background sits at `#F9FAFB`.
- **System Feedback**:
  - Success: `#16A36A` (Booking success, punctuality, driver arrival).
  - Warning: `#E9A23B` (Route delay, recurring schedule changes).
  - Error / SOS: `#D92D20` (Critical system alerts, emergency assistance trigger, route cancellation).
- **Map Vector Palette**:
  - Landmass: `#F4F1EA`
  - Roadways: `#E5E7EB`
  - Water Bodies: `#D4EAF7`
  - Parks & Open Spaces: `#E2F3E7`
  - Active Route Line & Hub Markers: `#07546A`

## Typography

The type scale utilizes Inter exclusively to achieve maximum systematic clarity, structural neutrality, and dense tabular numerical alignment for pricing, arrival clocks, and recurring route departure schedules.

- **Title & Primary Display (`headline-lg`, `headline-lg-mobile`)**: Reserved for main flow entry points (e.g., "Where are we heading?", "Weekly Commute Summary").
- **Section Headers (`section-title`)**: Applied to delineate logical modules such as "Saved Routes", "Upcoming Carpools", and "Payment & Subsidies".
- **Card Headers (`card-title`)**: Standardized for vehicle profiles, driver names, and pass classifications.
- **Body (`body-default`, `body-medium`)**: Default standard for dynamic transit instructions, address details, notes to driver, and terms.
- **Meta & Captions (`caption`, `label-sm`)**: Used for micro-copy, seat counts, ETA badges, car license plates, and tertiary timestamps.

## Layout & Spacing

The layout is optimized for single-hand mobile operations based on a standard 393x852 viewport.

- **Canvas Safe Frame**: Fixed horizontal screen margin of 20px (`1.25rem`), preserving thumb reach and preventing visual clipping on edge-to-edge curved smartphone displays.
- **Grid Layout**: Mobile layouts execute on a flexible single-column flow with sub-modules using 2 or 3-column micro-grids (such as seat selection or payment mode toggles) separated by a 16px (`1rem`) gutter.
- **Card Padding**: Interior padding for content cards is locked at 16px (`1rem`) to keep information density tight without clutter.
- **Vertical Hierarchy**:
  - Gaps between nested list items: 8px (`space-sm`).
  - Gaps between interactive sections: 20px (`space-lg`).
  - Separation between terminal actions and bottom floating trays: 24px (`space-xl`).
- **Thumb Zone Compliance**: Primary bottom navigation bars maintain a vertical footprint of 72px to 80px (including safe bottom inset). Modal drawer sheets pin critical conversion buttons directly above the lower boundary.

## Elevation & Depth

Visual hierarchy is established using crisp physical containment, surface color transitions, and diffuse micro-shadows rather than layered blurs or heavy skeuomorphism.

- **Base Canvas**: Sits at `#F5F7F8` without elevation.
- **Card Tier 1 (Resting Cards & Lists)**: `#FFFFFF` surface enclosed by a fine 1px structural outline of `#E4E7EC`. Shadow is minimal: `0px 1px 3px rgba(16, 24, 40, 0.05), 0px 1px 2px rgba(16, 24, 40, 0.03)`.
- **Card Tier 2 (Floating Pickups, Active Route Sheets & Drawers)**: `#FFFFFF` surface accompanied by a diffused light-tinted elevation shadow: `0px 8px 24px -4px rgba(7, 84, 106, 0.08), 0px 4px 12px -2px rgba(16, 24, 40, 0.04)`.
- **Interactive Modals & Overlays**: Positioned above a dim scrim of `#20262D` at 40% opacity.
- **Map Overlays**: Floating location toggles and recalibration pills utilize Tier 2 elevation to ensure separation from the underlying pale map features.

## Shapes

The design system maintains a balanced, approachable geometric profile through standardized radius scales:

- **Standard Cards and Panels**: 16px corner radius (`rounded-lg` adaptation) provides a friendly yet structured enclosure for cards, route summaries, and bottom sheets.
- **Input Fields and Selectors**: 12px corner radius matches modern hardware ergonomics and prevents visual crowding inside high-density forms.
- **Primary & Secondary Buttons**: 12px to 14px corner radius for full-width action blocks.
- **Chips, Category Tags & Status Pills**: Full rounded pill treatment (`9999px`) to emphasize tapability and distinguish meta tags from content cards.
- **Interactive Modals and Bottom Sheets**: Top corners rounded to 24px (`rounded-xl`), creating an intuitive bottom-up drawer affordance.

## Components

### Buttons
- **Primary Button**: Height of 52px–54px. Background `#07546A`, label in pure white 16px SemiBold (`action-btn`), 12px corner radius. Focus and active press trigger a shift to `#0B7183`.
- **Secondary / Outline Button**: Height 52px. Transparent background with 1.5px border in `#07546A`, label in `#07546A`.
- **Ghost / Tertiary Button**: Height 44px. Transparent background, secondary text `#667085` or `#07546A` with no border.
- **SOS / Emergency Action Button**: Height 44px or floating 48px circle. Background `#D92D20`, pure white icon and typography.

### Input Fields
- **Search & Destination Inputs**: Height of 52px. Background `#F9FAFB`, border 1px solid `#E4E7EC`, radius 12px. Leading icon in `#667085`, placeholder copy in `#98A2B3`. Active focus activates a 1.5px border of `#07546A` and surface shifts to `#FFFFFF`.

### Chips & Filter Tags
- **Default State**: Surface `#FFFFFF`, border 1px solid `#E4E7EC`, text `#667085`, pill-shaped, height 36px.
- **Selected / Active State**: Surface `#DDF8E9`, border 1px solid `#16A36A`, text `#07546A`, font weight 500.

### Lists & Recurring Schedule Rows
- **List Items**: Surface `#FFFFFF`, minimum row height 64px, separating dividers in 1px `#E4E7EC` inset by 16px.
- **Day Selector (Recurring Commutes)**: Row of 7 circular/rounded day-pills (M, T, W, T, F, S, S). Active commute days highlight in `#07546A` with white text; off days rest in `#F9FAFB` with `#667085`.

### Checkboxes & Radio Controls
- **Radio Buttons**: 20px circular indicator. Inactive has 1.5px border of `#E4E7EC`; selected state has `#07546A` ring with a solid center dot.
- **Checkboxes**: 20px square with 4px radius. Inactive has 1.5px border `#E4E7EC`; checked state fills with `#07546A` showing a white checkmark.

### Cards & Surfaces
- **Ride Card**: White container, 16px internal padding, 16px radius, bordered by 1px `#E4E7EC`. Split into departure timestamp, visual connector route bar, driver metadata chip, and price indicator.
- **Driver / Vehicle Verification Card**: Highlight card pairing vehicle model, license plate pill (neutral `#F5F7F8` with `#20262D` mono-styled font), and verification badge.

### Bottom Navigation Bar
- Height set to 72px–80px to accommodate bottom gesture insets. Solid `#FFFFFF` background with an upper border of 1px `#E4E7EC`.
- Inactive items display in `#667085`; active item displays in `#07546A` with a 4px mint `#DDF8E9` underline accent dot.