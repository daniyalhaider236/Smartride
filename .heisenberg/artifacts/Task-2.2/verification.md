# Task-2.2 verification

| Check | Result |
|---|---|
| Migration `c9e5a1b3d7f2`: upgrade, downgrade -1, upgrade (twice, after making `reviewed_by` ON DELETE SET NULL) | Passed; head `c9e5a1b3d7f2` |
| TC-02 step 2: four scans stored under `drivers/{driver_id}/` in private storage, each under 500 KB; submit -> `pending` | Passed (`test_tc02_upload_review_reveal_approve`) |
| TC-02 step 3: safety officer sees fields with the CNIC masked and no scan URLs; reveal of a scan and of the CNIC number each append a `sensitive_access_log` row (`CNIC_IMAGE`, `CNIC`); scan served with `Cache-Control: no-store` | Passed |
| TC-02 step 4: approve -> `approved`, reviewer recorded, driver notified ("You're verified"); second decision 409; no uploads after approval | Passed |
| TC-02 step 5: unknown rejection code 422; canned rejection -> `rejected` with reason shown to the driver; resubmission returns to `pending` and supersedes old scans | Passed |
| Dispatcher role: may see the queue and fields, cannot reveal (403) or decide (403); no audit rows written | Passed |
| Submit guards: missing kind, 5-digit CNIC, another driver's key, a 600 KB file, disallowed content type all refused; a signed upload link refuses another content type; a PUT link cannot be used to GET; a bad token is 403 | Passed (`test_submit_guards`) |
| Matching gate: with `require_verified_drivers` on, an unverified driver is not matched; off, matched | Passed |
| Full backend suite | 151 passed |
| Contract 0.2.0 validated (openapi-generator `validate`: no issues); Dart client regenerated | Passed |
| Web console: `tsc -b --noEmit`; vitest 8 passed (3 new: masked fields and audited scan/CNIC reveal, approve and canned reject, dispatcher cannot view or decide) | Passed |
| Mobile: `flutter analyze` no issues; `flutter test` 48 passed (7 new: crop + compression of a 3000x4000 capture to <= 500 KB at card aspect, blurry and dark captures rejected, unreadable bytes rejected, screen needs all four scans and a 13-digit CNIC, rejected driver sees the reason) | Passed |
| `flutter build apk --debug`; merged manifest has CAMERA, and no RECORD_AUDIO or WRITE_EXTERNAL_STORAGE | Passed |

Not verified:
- On the phone: live camera preview, guide frame alignment with the crop, and the blur threshold on real
  CNIC/licence photos. The threshold (Laplacian variance 60) is a heuristic and may need tuning on the device.
- S3/R2: only the local-disk adapter exists; a cloud bucket needs an account (human gate).
- Matching gate default: on outside development, off in development; existing demo drivers stay matchable locally.
