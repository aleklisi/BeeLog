# Tasks

## 1. Secure Firestore access

- [ ] 1.1 Add allowlist and access-control helpers to `firestore.rules`; verify with `make rules_test` that protected reads/writes deny missing config and non-allowlisted users while allowing an explicitly disabled list.
- [ ] 1.2 Add rules for clients to read only their own allowlist document and the access-control configuration, and deny client writes; verify the rules matrix with `make rules_test`.
- [ ] 1.3 Confirm public routes and collections remain available under their existing public rules; verify unauthenticated public reads with `make rules_test`.

## 2. Add signed-in access states

- [ ] 2.1 Load access configuration and the current user's normalized email document in the Firebase/Elm boundary; verify allowed, denied, missing, and malformed config states with `make elm_test`.
- [ ] 2.2 Show distinct “Brak dostępu” and configuration-error screens with email and sign-out action, without loading protected data; verify the state transitions and translated strings with `make elm_test` and `make e2e_test`.
- [ ] 2.3 Preserve public views for unauthenticated and non-allowlisted visitors; verify the public and signed-in paths with `make e2e_test`.

## 3. Verify rollout behavior

- [ ] 3.1 Add E2E fixtures for enabled, disabled, denied, and invalid-config cases; verify the full login experience with `make e2e_test`.
- [ ] 3.2 Review the deployment checklist and verify all affected requirements pass `make test_openspec` before enabling the switch in Firebase.
