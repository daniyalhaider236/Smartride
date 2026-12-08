# Task-2.2 Driver onboarding and document verification (FR02, UC02, TC-02)

Sources: final documentation FR02-01..03, UC02, activity fig 3.2.3, sequence fig 3.3.2, TC-02; project profile
sections 7 (CNIC images private, 15-minute presigned URLs, every admin access logged), 9 (allowed types) and 12
(`IStorageProvider`: S3Adapter | LocalDiskAdapter); DDR-0001 §2.3 (`sensitive_access_log`, built in Task-4.8).

## Flow

1. Driver asks for an upload URL per document (`cnic_front`, `cnic_back`, `licence`, `vehicle_registration`):
   `POST /me/driver-documents/upload-url {kind, content_type}` -> `{key, upload_url, expires_at}` (15 min).
2. App captures with a guided camera overlay, crops to the frame, rejects blurry captures (variance of the
   Laplacian) and re-encodes JPEG until under 500 KB, then `PUT`s the bytes to `upload_url`.
3. `POST /me/driver-documents/submit {cnic_number, licence_number, documents}`: every required kind present, each
   object exists, belongs to this driver and is <= 500 KB. Earlier documents are superseded; profile -> `pending`.
4. Staff console "Verifications": pending queue, case view with submitted fields beside the scans. CNIC number is
   masked; a scan or the CNIC number is shown only after an audited reveal (reason required, safety_officer or
   super_admin, log row committed before the URL or value leaves the server). Scan URLs live 15 minutes.
5. Approve -> `approved`; reject with a canned reason -> `rejected` + reason; driver notified through the outbox
   (kind `verification`). A rejected driver re-uploads and resubmits (back to step 1).

Canned reasons: the three in Genesis Q1.9 (CNIC expired, vehicle model mismatch, blurry licence scan). The full
catalogue is open in the documentation (`[TBD - source needed]`, Reconciliation E2); adding reasons is a code list.

## Storage

`LocalDiskStorage` implements `IStorageProvider` for development: objects under `services/backend/var/storage`
(git-ignored); presigned URLs are relative paths `/api/v1/storage/{token}` where the token is a signed JWT
(`typ: storage`, key, operation, content type, 15-minute expiry). The upload endpoint enforces the signed content
type and the 500 KB limit. No public object URLs exist: every read needs a fresh signed token. An S3/R2 adapter
needs an account (human gate) and drops in behind the same port.

## Matching eligibility

The activity diagram makes approval the entry to the matching pool. Setting `require_verified_drivers` (default:
on outside development, off in development so existing demo data and tests keep working) adds
"driver profile approved" to the matching and reassignment driver pools.

## Data

- `driver_profiles`: `cnic_number`, `licence_number`, `submitted_at`, `reviewed_at`, `reviewed_by`
  (staff id), `rejection_code`.
- `driver_documents`: id, driver, kind, storage_key, content_type, size_bytes, created_at, `status`
  `submitted|superseded`.
- Outbox kind `verification`.

## Invariants and risks

- Audit row durable before any reveal; reveal roles only; reasons required.
- CNIC number never in logs or list views; masked in the case view.
- Keys are server-generated under `drivers/{driver_id}/`; a driver cannot submit someone else's key.
- Risk: blur threshold is a heuristic tuned on test images; it can be adjusted without contract changes.
