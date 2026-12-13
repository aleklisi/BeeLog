# Tasks

## 1. Implement membership data and rules

- [ ] 1.1 Extend the Elm `Apiary` model and decoder with `memberEmails`, `memberRoles`, and the resolved `role` (`owner`/`editor`/`viewer`), defaulting missing fields to empty and `owner`; add normalized-email, role, self-invite, duplicate, malformed-address, and limit validation helpers; verify with `make elm_test`.
- [ ] 1.2 Add the JS membership write path on the apiary document: one transaction for invite/role change/removal that keeps `memberEmails` and `memberRoles` consistent, self-leave using `arrayRemove` plus map-key deletion, member self-removal during account deletion, and owner-only reordering (never send shared apiaries); verify with `make elm_test` and `make e2e_test`.
- [ ] 1.3 Add Firestore rule helpers `memberRole`, `canReadApiary`, and `canEditApiary` using one apiary `get()`; apply role checks to the apiary, `hives`, and hive subcollections; enforce immutable `adminId`, owner-only membership writes, editor update whitelist (`name`, summary counters, `updatedAt`), the 10-member limit, unique normalized emails, no owner in `memberEmails`, role values, array/map consistency, and validated self-leave; verify the owner/editor/viewer/outsider and membership matrix with `make rules_test`.
- [ ] 1.4 Add discovery of shared apiaries with `where('memberEmails', 'array-contains', normalizedEmail)` on `pasieczyska` (no `orderBy`, no new index); merge owned and shared results by `id` without duplicates, attach the role, sort by `order`, skip child fetches for shared apiaries with summary counters, and skip summary persistence for viewers; verify with `make elm_test` and `make e2e_test`.

## 2. Add sharing UI

- [ ] 2.1 Add the owner-only **Udostępnij** section to apiary settings: member list with email and role, add form with role select (default `editor`), role change, removal with confirmation, inline PL/EN validation, limit message, no-email notice, and the allowlist message when the invited address cannot be verified; verify with `make e2e_test`.
- [ ] 2.2 Mark shared apiaries with their role, hide owner-only actions (delete apiary, type change, reordering, sharing section) from editors and viewers, keep viewer writes unavailable, and add the leave-apiary action with confirmation; verify with `make e2e_test`.
- [ ] 2.3 Remove the user's address from shared apiaries during account deletion without touching the owner's apiary or hives; verify with `make e2e_test` and `make rules_test`.

## 3. Verify access and performance

- [ ] 3.1 Verify that `firestore.indexes.json` is unchanged, a session without shares returns no apiary documents, owner operations keep the same number of rules document accesses, and collaborator settings render without extra reads; record the measured/verified result in `notes_and_questions.md`.
- [ ] 3.2 Add E2E fixtures for invite, next-login discovery, editing a hive and a ulik as the invited editor, role downgrade to viewer, removal, and leaving; verify with `make e2e_test`.
- [ ] 3.3 At archive time, update the `Purpose` section of `openspec/specs/firestore-access-control/spec.md` by hand: OpenSpec ignores a delta `Purpose` when the main spec already has one, so the stale "Collaborator sharing is not supported" sentence would otherwise remain.
- [ ] 3.4 Run `make elm_test`, `make rules_test`, `make e2e_test`, and `make test_openspec`; resolve all failures before marking the change complete.
