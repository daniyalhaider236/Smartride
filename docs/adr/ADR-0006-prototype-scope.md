# ADR-0006: 30% Prototype Scope and Interim Decisions

- **Status:** ACCEPTED
- **Archetype:** ADR
- **Date:** 2026-12-03
- **Decision Owner:** Project owner, who adopted the suggested answers in a working session. Co-member and supervisor sign-off are not recorded.
- **Applies to:** the 30% prototype due 2026-12-14 only. It supersedes no earlier record.

## 1. Context and Problem Statement

A working prototype of the main user journey is due on 2026-12-14. The booking lifecycle, API contract and parts of the data model are undefined (`docs/knowledge-base/OPEN_QUESTIONS_AND_RISKS.md`: B-02, G-01, G-02).

## 2. Decision Drivers

Fixed date; two developers; a demonstrable end-to-end journey; no contradiction of ratified records.

## 3. Considered Options

| # | Option | Outcome |
|---|---|---|
| 1 | Clickable screens without a backend | Rejected: the prototype must work |
| 2 | Every documented feature, shallow | Rejected: too broad for the date and blocked by open decisions |
| 3 | One working vertical slice | **Chosen** |
| 4 | Backend and algorithm demo only | Rejected: no user journey |

## 4. Decision Outcome

| Topic | Decision for the prototype |
|---|---|
| Journey | Log in → choose role → set commute → confirm → match → track → complete |
| Assignment | Automatic matching after confirmation; no bargaining and no driver picking |
| API contract | Drafted for these steps only, before the code that uses it |
| Data model | Add a shared vehicle trip and a morning/return `leg` field |
| Login | Firebase phone OTP with test numbers (ADR-0001) |
| Undesigned screens | Built in the FDR-0002 style |

**Deferred:** payments, bargaining, SOS delivery to contacts, rider verification, ML models, full genetic algorithm, reassignment, chat, web admin. A basic "save SOS alert" action is added only if time remains.

**Not decided here:** how matching is triggered during a demonstration; the contents of the API contract and schema.

## 5. Consequences

- **Positive:** the journey can be built without the open product decisions.
- **Negative:** the prototype's matching is not the research optimiser, and deferred areas remain undecided.

## 6. 6-Month Reversibility Strategy

The simple matcher sits behind the same interface the genetic optimiser will implement, so it can be replaced without changing the app. Schema changes follow expand-contract (DDR-0001).
