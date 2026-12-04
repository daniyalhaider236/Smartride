# Task-4.9 Verification

| Check | Result |
|---|---|
| Contract 0.1.1 validates (openapi-spec-validator) | VERIFIED |
| Client generation and build_runner | VERIFIED: 104 outputs, app compiles against it |
| `flutter analyze` | VERIFIED: no issues |
| Tests: envelope error mapping, offline mapping, concurrent expired calls refresh once then succeed, failed refresh clears session and reports expiry | VERIFIED: 9 of 9 app tests pass |
| Real request from the phone to the backend | NOT YET: exercised by login in Task-4.3 |
| Backend unaffected by the schema change | VERIFIED: response shapes unchanged |
