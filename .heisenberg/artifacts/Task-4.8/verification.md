# Task-4.8 verification

| Check (TC-13 step) | Result |
|---|---|
| Migration `e5f1a3b9c7d2` (staff_users, sensitive_access_log + append-only trigger) upgrade, downgrade, upgrade | Clean |
| `tests/test_admin.py` step 1: login sets `sr_staff` HttpOnly SameSite=Strict; 5 wrong passwords lock the account (right password then refused) with one generic message | Passed |
| App bearer tokens rejected on admin routes; a staff token rejected on app routes | Passed |
| Steps 2-3: NEW -> ACKNOWLEDGED -> INVESTIGATING -> RESOLVED; skipping is 409; resolving without a note 422; history kept with names and the note; one "alert reviewed" notice queued for the rider | Passed |
| Step 4: dispatcher phone reveal -> 403 FORBIDDEN envelope; safety officer reveal returns the number after one sensitive_access_log row (PHONE_NUMBER, reason); DELETE on that table raises "append-only" | Passed |
| Fleet: started trip with uploaded GPS appears with driver, position and riders | Passed |
| Full backend suite | 123 passed |
| `apps/web-admin`: `tsc -b --noEmit` clean; `vitest run` 5 passed (virtualised queue + filters, acknowledge call, resolve needs a note, reveal hidden for dispatchers / works for safety officers, login error) ; `vite build` ok | Passed |
| Step 5 by hand in the built-in browser (temporary preview staff and rider, all removed afterwards): login page; console with live Lahore map, header counts, open queue with ESCALATED SOS; acknowledge -> investigate -> resolve with note (history shown, queue updated); new SOS raised while open -> red "New SOS from Sara" banner, map flew to it, listed "1s ago"; dispatcher sees "Only a safety officer can reveal phone numbers" | Checked |
| Found in the browser and fixed: login card squeezed (Tailwind `max-w-sm` read my `sm` spacing token); map tiles missing (MapLibre 6 worker broken by Vite pre-bundling, excluded); sign-out stayed on the console and a 401 loop on reload (401 now returns to login, not for the sign-in check itself); banner covered the header counter | Fixed and rechecked |

Not verified:
- Phone reveal in the browser on real data (would expose the owner's number and write a permanent audit row under a
  temporary account); covered by backend and component tests.
- Playwright golden path (TC-13 step 5 as written): needs a browser download; done by hand instead.
- CNIC/photo reveals (no driver documents yet, FR02); dispatcher reassignment between on-duty staff (UC13 alternative).
- Production cookie `Secure` flag (set when APP_ENV=production) and serving the console behind Nginx at /admin.
