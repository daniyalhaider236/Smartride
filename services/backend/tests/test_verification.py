"""Driver onboarding and document verification (Task-2.2; documentation FR02-01..03, UC02, TC-02 steps 2-5).

TC-02 step 1 (guided capture, legibility check, compression) runs on the phone and is covered by the Flutter tests.
"""

import uuid

import pytest
from sqlalchemy import select

from tests.test_admin import console
from tests.test_matching import (  # noqa: F401 - the autouse guard keeps these tests off real data
    ON_ROUTE, SAT_MORNING, SUNDAY, make_driver, make_rider, run, sunday_is_free_of_real_data)

from app.core.config import get_settings
from app.core.db import get_sessionmaker
from app.db.models import Outbox, SensitiveAccessLog
from app.services import verification as v

JPEG = b"\xff\xd8\xff\xe0" + b"\x00" * 40_000  # 40 KB stand-in for a compressed scan
DOCS = ("cnic_front", "cnic_back", "licence", "vehicle_registration")


@pytest.fixture(autouse=True)
def private_storage(tmp_path, monkeypatch):
    monkeypatch.setattr(get_settings(), "storage_dir", str(tmp_path))
    return tmp_path


async def upload(client, h, kind, body=JPEG, content_type="image/jpeg"):
    r = await client.post("/api/v1/me/driver-documents/upload-url", headers=h,
                          json={"kind": kind, "content_type": content_type})
    assert r.status_code == 200, r.text
    d = r.json()["data"]
    assert d["upload_url"].startswith("/api/v1/storage/") and d["max_bytes"] == 500 * 1024
    put = await client.put(d["upload_url"], content=body, headers={"Content-Type": content_type})
    return d["key"], put


async def upload_all(client, h):
    keys = {}
    for kind in DOCS:
        keys[kind], put = await upload(client, h, kind)
        assert put.status_code == 200, put.text
    return keys


async def submit(client, h, keys, cnic="35202-1234567-1"):
    return await client.post("/api/v1/me/driver-documents/submit", headers=h,
                             json={"cnic_number": cnic, "licence_number": "LHR-12345", "documents": keys})


async def me_id(client, h):
    return (await client.get("/api/v1/me", headers=h)).json()["data"]["id"]


async def test_tc02_upload_review_reveal_approve(client, firebase_token, at, private_storage):
    at(SAT_MORNING)
    h = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    did = await me_id(client, h)
    assert (await client.get("/api/v1/me/driver-documents", headers=h)).json()["data"]["status"] == "unverified"

    # Step 2: stored privately under the driver's prefix, case PENDING
    keys = await upload_all(client, h)
    assert all(k.startswith(f"drivers/{did}/") for k in keys.values())
    stored = list(private_storage.rglob("*.jpg"))
    assert len(stored) == 4 and all(p.stat().st_size < 500 * 1024 for p in stored)
    r = await submit(client, h, keys)
    assert r.status_code == 200, r.text
    assert r.json()["data"]["status"] == "pending" and r.json()["data"]["documents"] == sorted(DOCS)

    # Step 3: the safety officer sees the fields with the CNIC masked, then reveals a scan: audited first
    await console(client, "safety_officer")
    q = (await client.get("/api/v1/admin/verifications")).json()["data"]
    assert did in [c["driver_id"] for c in q]
    case = (await client.get(f"/api/v1/admin/verifications/{did}")).json()["data"]
    assert case["fields"]["cnic_number"] == "35202-*******-1" and case["fields"]["vehicle"]["plate"] == "LEA-1"
    assert "1234567" not in str(case) and all("url" not in d for d in case["documents"])
    cnic_doc = next(d for d in case["documents"] if d["kind"] == "cnic_front")
    r = await client.post(f"/api/v1/admin/verifications/{did}/documents/{cnic_doc['id']}/reveal",
                          json={"reason": "TC-02 identity check"})
    assert r.status_code == 200, r.text
    img = await client.get(r.json()["data"]["url"])
    assert img.status_code == 200 and img.content == JPEG and "no-store" in img.headers["cache-control"]
    r = await client.post(f"/api/v1/admin/verifications/{did}/reveal-cnic", json={"reason": "Match against scan"})
    assert r.json()["data"]["cnic_number"] == "35202-1234567-1"
    async with get_sessionmaker()() as s:
        logs = (await s.execute(select(SensitiveAccessLog).where(
            SensitiveAccessLog.target_user_id == uuid.UUID(did)))).scalars().all()
    assert sorted(x.resource_type for x in logs) == ["CNIC", "CNIC_IMAGE"]

    # Step 4: approve -> APPROVED, driver notified; deciding again is refused
    r = await client.post(f"/api/v1/admin/verifications/{did}/approve", json={})
    assert r.status_code == 200 and r.json()["data"]["status"] == "approved"
    assert r.json()["data"]["reviewed_by"] == "Test safety_officer"
    assert (await client.post(f"/api/v1/admin/verifications/{did}/approve", json={})).status_code == 409
    async with get_sessionmaker()() as s:
        told = (await s.execute(select(Outbox).where(Outbox.user_id == uuid.UUID(did),
                                                     Outbox.kind == "verification"))).scalars().all()
    assert [o.title for o in told] == ["You're verified"]
    assert (await client.get("/api/v1/me/driver-documents", headers=h)).json()["data"]["status"] == "approved"
    r = await client.post("/api/v1/me/driver-documents/upload-url", headers=h,
                          json={"kind": "licence", "content_type": "image/jpeg"})
    assert r.status_code == 409  # approved: no new uploads


async def test_tc02_step5_canned_rejection_and_resubmission(client, firebase_token, at):
    at(SAT_MORNING)
    h = await make_driver(client, firebase_token, "Imran Ali", seats=2)
    did = await me_id(client, h)
    assert (await submit(client, h, await upload_all(client, h))).status_code == 200
    await console(client, "safety_officer")
    bad = await client.post(f"/api/v1/admin/verifications/{did}/reject", json={"rejection_code": "MADE_UP"})
    assert bad.status_code == 422
    r = await client.post(f"/api/v1/admin/verifications/{did}/reject", json={"rejection_code": "LICENCE_BLURRY"})
    assert r.status_code == 200 and r.json()["data"]["status"] == "rejected"
    status = (await client.get("/api/v1/me/driver-documents", headers=h)).json()["data"]
    assert status["status"] == "rejected" and status["rejection_reason"] == "Blurry licence scan"

    # Re-upload path: a new set goes back to pending and the old scans are superseded
    assert (await submit(client, h, await upload_all(client, h))).json()["data"]["status"] == "pending"
    case = (await client.get(f"/api/v1/admin/verifications/{did}")).json()["data"]
    assert len(case["documents"]) == 4 and case["rejection_code"] is None


async def test_dispatchers_cannot_reveal_or_decide(client, firebase_token, at):
    at(SAT_MORNING)
    h = await make_driver(client, firebase_token, "Hamza Riaz", seats=2)
    did = await me_id(client, h)
    await submit(client, h, await upload_all(client, h))
    await console(client, "dispatcher")
    case = (await client.get(f"/api/v1/admin/verifications/{did}")).json()["data"]  # may see the queue and fields
    doc = case["documents"][0]["id"]
    assert (await client.post(f"/api/v1/admin/verifications/{did}/documents/{doc}/reveal",
                              json={"reason": "curious"})).status_code == 403
    assert (await client.post(f"/api/v1/admin/verifications/{did}/approve", json={})).status_code == 403
    async with get_sessionmaker()() as s:
        assert (await s.execute(select(SensitiveAccessLog).where(
            SensitiveAccessLog.target_user_id == uuid.UUID(did)))).scalars().all() == []


async def test_submit_guards(client, firebase_token, at):
    at(SAT_MORNING)
    h = await make_driver(client, firebase_token, "Usman Tariq", seats=2)
    other = await make_driver(client, firebase_token, "Faisal Noor", seats=2)
    keys = await upload_all(client, h)
    assert (await submit(client, h, {k: keys[k] for k in DOCS[:3]})).json()["error"]["details"]["missing"] == [
        "vehicle_registration"]
    assert (await submit(client, h, keys, cnic="12345")).status_code == 422
    theirs = await upload_all(client, other)
    assert (await submit(client, h, {**keys, "licence": theirs["licence"]})).status_code == 422  # not your key
    big, put = await upload(client, h, "licence", body=b"\xff\xd8" + b"\x00" * (600 * 1024))
    assert put.status_code == 200  # storage accepts up to 15 MB; the 500 KB document rule is enforced on submit
    assert (await submit(client, h, {**keys, "licence": big})).status_code == 422
    _, wrong_type = await upload(client, h, "licence", content_type="image/png")
    assert wrong_type.status_code == 200
    r = await client.post("/api/v1/me/driver-documents/upload-url", headers=h,
                          json={"kind": "licence", "content_type": "text/html"})
    assert r.status_code == 422
    # A signed upload link only takes the content type it was signed for, and a GET link cannot upload
    r = await client.post("/api/v1/me/driver-documents/upload-url", headers=h,
                          json={"kind": "licence", "content_type": "image/jpeg"})
    url = r.json()["data"]["upload_url"]
    assert (await client.put(url, content=JPEG, headers={"Content-Type": "text/html"})).status_code == 422
    assert (await client.get(url)).status_code == 403
    assert (await client.get("/api/v1/storage/not-a-token")).status_code == 403


async def test_only_approved_drivers_are_matched_when_required(client, firebase_token, at, monkeypatch):
    """Activity fig 3.2.3: approval is the entry to the matching pool (on by default outside development)."""
    monkeypatch.setattr(get_settings(), "require_verified_drivers", True)
    at(SAT_MORNING)
    await make_driver(client, firebase_token, "Kamran Butt", seats=2)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    assert (await run(client, rider))["riders_assigned"] == 0
    monkeypatch.setattr(get_settings(), "require_verified_drivers", False)
    assert (await run(client, rider))["riders_assigned"] == 1


def test_masking_and_catalogue():
    assert v.mask_cnic("3520212345671") == "35202-*******-1" and v.mask_cnic(None) is None
    assert set(v.REJECTIONS) == {"CNIC_EXPIRED", "VEHICLE_MISMATCH", "LICENCE_BLURRY"}
