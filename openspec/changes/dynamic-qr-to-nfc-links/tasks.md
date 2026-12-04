# Tasks

## 1. Mapping model and access rules

- [ ] 1.1 Add `qrMappings/{code}` storage and typed validation for supported target types and canonical internal paths; verify invalid external/unsupported paths are rejected by unit tests.
- [ ] 1.2 Implement cryptographically random 7-character Crockford Base32 generation with rejection sampling, five collision retries, and immutable codes; verify collision and retry behavior with tests.
- [ ] 1.3 Add Firestore rules for owner create/list/update, public get of active mappings only, and immutable owner/code fields; verify public inactive reads and cross-owner writes fail with `make rules_test`.

## 2. Public resolution and base-path routing

- [ ] 2.1 Resolve `/q/{code}` before Elm initialization, load only an active mapping, and route to its canonical destination using `history.replaceState`; verify direct entry and refresh route correctly with `make e2e_test`.
- [ ] 2.2 Generate and resolve the stable `/q/{code}` route on the Firebase Hosting root domain; verify direct entry and refresh on the root path with focused routing tests.
- [ ] 2.3 Notify Elm explicitly after history replacement and display localized retry/not-found/inactive states; verify invalid codes never leave a blank screen and Back returns to the prior page with `make e2e_test`.

## 3. Owner management UI

- [ ] 3.1 Add QR generation, preview, copy, PNG/SVG download, destination change across supported owner resources, and reversible deactivation to the specified resource settings; verify owner flows with `make e2e_test`.
- [ ] 3.2 Reuse the QR helper from `apiary-offer-and-promo-materials` when available, otherwise extract one shared utility; verify only one QR encoding implementation remains.
- [ ] 3.3 Add PL/EN and light/dark accessible labels and feedback without logging codes or destinations; verify keyboard, touch, and translation states with `make e2e_test`.

## 4. Verification and documentation

- [ ] 4.1 Add unit and emulator rules coverage for code generation, allowed target paths, ownership, active public reads, and immutable mapping fields; verify with `make elm_test` and `make rules_test`.
- [ ] 4.2 Document the QR lifecycle, supported targets, public fields, and limitation that scan analytics are absent; verify links and commands in the relevant docs.
- [ ] 4.3 Run `make test_openspec`, `make rules_test`, `make elm_test`, and `make e2e_test`; verify direct `/q/{code}` resolution passes without server-side code.
