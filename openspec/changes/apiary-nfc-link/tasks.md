# Tasks

## 1. Model and persist apiary NFC links

- [x] 1.1 Add `nfcLink` to the apiary model and decoder with an empty-string fallback; verify old Firestore documents still decode with `make elm_test`.
- [x] 1.2 Implement explicit assign/clear, trim-only comparison, apiary duplicate blocking, and cross-entity collision warnings; verify the validation cases with `make elm_test`.
- [x] 1.3 Extend Firestore rule tests for owner write and unauthorized write; verify with `make rules_test`.

## 2. Add NFC editing and navigation

- [x] 2.1 Add the apiary NFC editor, copy action, read/write actions, PL/EN text, and unsupported/error/busy states using `Ui.Nfc`; verify visual states and manual fallback with `make e2e_test`.
- [x] 2.2 Add `#apiary/{apiaryId}` parsing for initial load and hash changes, including pending navigation before sign-in/data load; verify owner, missing-apiary, and post-login cases with `make e2e_test`.
- [x] 2.3 Decode only the first supported NFC URL/text record and report unsupported tags; verify supported and unsupported record handling with `make elm_test` and `make e2e_test`.

## 3. Verify integration

- [x] 3.1 Confirm NFC links are excluded from public profile/directory payloads and existing deep links remain unchanged; verify with `make e2e_test`.
- [x] 3.2 Run `make test_openspec` and `make rules_test` to verify requirements and access control.
