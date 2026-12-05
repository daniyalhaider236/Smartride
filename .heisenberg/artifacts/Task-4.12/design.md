# Task-4.12 Daily travel-or-skip

## Purpose
Each evening the rider sees the next day and says "I'm going" or "Skip" until 22:00 PKT. Doing nothing means going
(ADR-0006, DDR-0001).

## Files
- `lib/features/rides/presentation/day_choice_card.dart`: one card per service date; one choice applies to every
  still-open leg of that day; status chip; after the deadline the buttons go and the card says choices are closed.
- `lib/features/rides/presentation/rides_tab.dart`: Rides tab (today and tomorrow) and `NextChoiceCard` on Home.
- Shell: rider Rides tab and the home card replace the placeholders.

## Rules
- Deadline comes from the server (`confirm_deadline`); the device clock only hides buttons. If the server says
  `CONFIRMATION_LOCKED`, its message is shown and the list is refreshed.
- A scheduled ride past its deadline is shown as "Going" (silence means confirmed), matching the server.
