# Task-4.11 Verification

| Check | Result |
|---|---|
| `flutter analyze`, `flutter test` | VERIFIED: no issues, 20 passed (incl. availability draft round-trip keeps the return window) |
| On device: driver home shows "Set route" when none exists (GET 404 handled) | VERIFIED (backend log, no error shown) |
| On device: invalid route rejected with a message | VERIFIED: three `PUT /driver/availability` 422 responses before a valid save |
| On device: route saved | VERIFIED: PUT 200; database row Ichra → Comsats University, Mon–Fri, 2 seats, active |
| On device: pause and resume switch | VERIFIED: two further PUT 200 responses; final state active |
