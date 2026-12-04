# Tasks

## 1. Implement collaborator data and rules

- [ ] 1.1 Add collaborator model/decoder and normalized-email validation for self-invite, duplicate, malformed address, and limit cases; verify with `make elm_test`.
- [ ] 1.2 Add Firestore rule helpers and role-based permissions across apiaries, hives, notes, and related subcollections, including allowlist checks and null-email denial; verify the owner/editor/viewer/outsider matrix with `make rules_test`.
- [ ] 1.3 Add collaborator collection-group index and discovery query; verify the index is declared and the query returns only matching shared apiaries with `make rules_test`.

## 2. Add discovery and management UI

- [ ] 2.1 Merge owned and shared apiaries without duplicates and retain the collaborator role; verify owner and shared listings with `make elm_test` and `make e2e_test`.
- [ ] 2.2 Add owner-only invite, role-change, and removal controls plus inline PL/EN validation; verify role management, privacy, and limit behavior with `make e2e_test`.
- [ ] 2.3 Add collaborator view-only role display and leave-apiary action, with next-login invitation messaging and no email-sending flow; verify with `make e2e_test`.
- [ ] 2.4 Add best-effort collaborator cleanup during account deletion without deleting the owner's apiary; verify with `make e2e_test` and `make rules_test`.

## 3. Verify access lifecycle

- [ ] 3.1 Add E2E fixtures for invite, next-login discovery, role update, removal, and leaving; verify the complete flow with `make e2e_test`.
- [ ] 3.2 Run `make elm_test`, `make rules_test`, `make e2e_test`, and `make test_openspec`; resolve all failures before marking the change complete.
