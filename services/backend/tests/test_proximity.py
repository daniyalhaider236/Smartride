import uuid
from datetime import time

from app.domain.matching.proximity import Candidate, assign

A, B = uuid.uuid4(), uuid.uuid4()


def ride():
    return uuid.uuid4()


def test_never_exceeds_seats_and_prefers_smaller_detour():
    r1, r2, r3 = ride(), ride(), ride()
    cands = [Candidate(r, A, time(7, 30), 100) for r in (r1, r2, r3)] + [Candidate(r3, B, time(7, 30), 900)]
    got = assign(cands, {A: 2, B: 1})
    assert list(got.values()).count(A) == 2
    assert len(got) == 3


def test_hardest_rider_placed_first():
    flexible, stuck = ride(), ride()
    cands = [Candidate(flexible, A, time(7, 0), 10), Candidate(flexible, B, time(7, 0), 50),
             Candidate(stuck, A, time(8, 0), 500)]
    got = assign(cands, {A: 1, B: 1})
    assert got == {stuck: A, flexible: B}


def test_unplaceable_rider_left_out():
    r1, r2 = ride(), ride()
    got = assign([Candidate(r1, A, time(7, 0), 1), Candidate(r2, A, time(7, 5), 2)], {A: 1})
    assert len(got) == 1


def test_no_drivers_no_assignments():
    assert assign([], {A: 3}) == {}
