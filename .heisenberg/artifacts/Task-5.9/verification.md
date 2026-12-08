# Task-5.9 verification: two-way ratings and punctuality (FR14-01)

Run on 2026-12-09 against the local PostgreSQL 16 + PostGIS database.

## Backend

- Migration `f3b9d5e7a1c2`: ran upgrade, downgrade and upgrade, each step run and
  checked on its own. Head is `f3b9d5e7a1c2`.
- `tests/test_ratings.py`, 5 tests, all pass:
  - `test_smoothed_scores_and_priority`:
    - with no data, the scores equal the old defaults (4.5 stars, 0.9);
    - one 5-star rating moves 4.5 only to 4.58;
    - a late tag lowers rider punctuality;
    - many no-shows hit the 0.5 priority floor;
    - **TC-14 step 4:** alpha is 1.0 at 0 trips and 0.2 at 30.
  - `test_a_habitually_late_rider_loses_a_contested_seat`: both the greedy matcher and
    the GA give the single seat to the punctual rider. With equal priorities,
    behaviour is unchanged.
  - `test_tc14_two_way_ratings_feed_scores_and_punctuality`:
    - both sides see the ride in `pending`, each with their own tag list;
    - **step 1:** a rider rating (5 stars with tags) and a driver rating (3 stars,
      tagged late) are stored against the ride instance, with the correct rater and
      ratee;
    - **step 2:** a duplicate gives 409, and a direct `UPDATE` is refused by the
      append-only trigger;
    - **step 3:** the nightly `refresh_all` stores the smoothed driver rating and
      punctuality instead of the defaults, and `refresh_riders` lowers the rider's
      punctuality score and so their priority;
    - **step 4:** stored alpha equals `alpha(1)`.
  - `test_who_and_when_may_rate`:
    - a stranger gets 404, and so does an unknown ride;
    - a tag from the other direction gets 422, and so does 6 stars;
    - after 7 days the ride leaves `pending` and rating it gives 409.
  - `test_unfinished_or_no_show_rides_cannot_be_rated`: a no-show ride cannot be
    rated (409, not in `pending`), but the no-show still lowers rider punctuality.
- The tests do not commit rider punctuality: the refresh runs inside a rolled-back
  session, so real users are left to the nightly job.
- Full backend suite: **164 passed** in 166 s.

## Contract

- `openapi.yaml` is now 0.2.2. It adds `GET /api/v1/ratings/pending` and
  `POST /api/v1/ratings`, plus the schemas PendingRating, RatingTag, RatingInput and
  Rating.
- openapi-generator 7.28.0 `validate`: no issues. The Dart client was regenerated.

## Mobile

- `flutter analyze`: no issues.
- `flutter test`: **57 passed**. The 3 new tests are in
  `test/features/ratings/rating_cards_test.dart`:
  - the rider prompt opens the sheet;
  - nothing can be sent without stars;
  - 4 stars with "Clean vehicle" sends `r1:4:clean_vehicle`, and the prompt goes away;
  - the driver prompt can be skipped without sending anything;
  - with nothing pending, nothing is shown.
- The prompts appear at the top of Rides (rider) and Trips (driver). The pending list
  refreshes when a trip completes on the live trip screen.

## Not verified or not built

- **On a phone:** not tried on the phone yet.
- **Product decisions, not built:**
  - automatic suspension of "reckless" drivers: genesis Q3.13 states the intent, but
    no threshold is decided;
  - the ≥95% punctuality "Green Commute" badge and fare discount.
- **Rating window:** the 7-day window to rate is an implementation choice and is
  recorded in design.md.
