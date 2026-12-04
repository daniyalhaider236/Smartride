# FDR-0001: The Extended Muses Design System Tokens & Ethereal Glass Archetype

- **Status:** ACCEPTED for the web admin portal; mobile app visual theme SUPERSEDED by FDR-0002 (2026-12-03)
- **Date:** 2026-10-12
- **Authors:** Daniyal Haider, Umer Khalid
- **Supervisor:** Dr. Tahir Maqsood
- **Deciders:** Architecture Review Board (Daniyal Haider, Umer Khalid)
- **Supersedes:** N/A

---

## 1. Context and Problem Statement
SmartRide interfaces include a mobile commuter/driver Flutter app and an operations dispatcher dashboard. Typical AI-generated interfaces suffer from generic templates, low visual hierarchy, uncalibrated contrast, and inconsistent spacing.

Under Heisenberg OS Rule 02 and Rule 04, the frontend must adhere to **The Extended Muses Studio** (Picasso design tokens, Escher data seams, Vermeer visual precision).

## 2. Decision Outcome
**Chosen Architecture: Ethereal Glass Design Archetype with Strict Design Tokens (`design-system/tokens.json`)**

### 2.1 Aesthetic Archetype: Ethereal Glass
- **Visual Language:** High-end modern transport dashboard; translucent dark-mode glassmorphism (`backdrop-blur-md`), deep slate canvas (`#0b0f19`), crisp semantic accents (emerald `#10b981` for confirmed rides, amber `#f59e0b` for pending requests, crimson `#ef4444` for emergency SOS).
- **Double-Bezel Card Architecture (Doppelrand):** Nested hardware card containers with an outer subtle border (`rgba(255,255,255,0.08)`) and inner hairline divider (`rgba(255,255,255,0.04)`).
- **Typography:** Modern geometric grotesque font hierarchy (Plus Jakarta Sans / Geist; Inter/Roboto default slop banned).

### 2.2 Token Governance (The Zero-Arbitrary Rule)
- Single source of truth: `design-system/tokens.json`.
- **Non-Negotiable Rule:** Zero raw hex values and zero arbitrary pixel sizes permitted in Tailwind JSX or Flutter Dart widgets. All styling must reference token keys:
  - Colors: `token('color.surface.glass')`, `token('color.accent.primary')`
  - Radii: `token('radius.sm')`, `token('radius.md')`, `token('radius.lg')`
  - Spacing: `token('spacing.md')`, `token('spacing.xl')`

### 2.3 Vermeer 6 Interactive States
Every interactive element (buttons, cards, chips, form inputs) must explicitly support all six visual states:
1. `default`: Resting glass surface.
2. `hover`: Subtle luminescence increase (+5% brightness, subtle scale).
3. `active`: Tactile depression (scale 0.98, border highlight).
4. `focus-visible`: 2px high-contrast ring with offset.
5. `disabled`: Opacity 40%, cursor not-allowed, interaction blocked.
6. `loading`: Animated shimmer or spinner, interaction locked to prevent double-submit.

### 2.4 Mobile Driver Safety & Touch Standards
- Minimum touch target: **$48 \times 48\text{dp}$** for all critical actions (Accept ride, Slide-to-Confirm, SOS button).
- Driver mode enforces high-contrast night aesthetics to prevent driver screen glare while operating vehicles.

## 3. Consequences
- **Positive:** Distinctive, aerospace-grade visual polish; complete brand consistency across Flutter and React; passes all automated token linters in CI.
- **Negative:** Requires initial compilation of `design-system/tokens.json` in Task-1.8 before writing UI code.
