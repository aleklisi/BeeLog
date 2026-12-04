# Tasks

## 1. Add profile model and security

- [ ] 1.1 Add profile model/decoder and shared slug validation for format, reserved paths, and length; verify valid/invalid cases and collisions with `make elm_test`.
- [ ] 1.2 Add Firestore rules for published public reads and owner-only draft/write access, including immutable ownership; verify the rules matrix with `make rules_test`.
- [ ] 1.3 Add and validate the `published` plus `updatedAt` directory index; verify the index is present and the query shape matches it.

## 2. Add profile management and public routes

- [ ] 2.1 Add profile settings, preview, publication toggle, telephone/address/location fields, photo processing, and slug-change confirmation; verify validation and publication states with `make e2e_test`.
- [ ] 2.2 Implement pathname routing for `/{slug}` and `/nasze-pasieki` while retaining hash routes; verify direct loads and browser back/forward with `make e2e_test`.
- [ ] 2.3 Render profile content using the allowed Markdown subset and sanitizer, with no active raw HTML; verify hostile markup and external links with `make e2e_test`.
- [ ] 2.4 Add the published-only list query and lazily loaded Leaflet map with a 100-result limit; verify published filtering, list/map markers, empty state, and no map load on other paths with `make e2e_test`.

## 3. Complete lifecycle and verify

- [ ] 3.1 Add manual owner profile deletion and connect profile cleanup to the existing account-deletion flow; verify profile removal does not delete apiaries with `make e2e_test` and `make rules_test`.
- [ ] 3.2 Add PL/EN text, light/dark styling, loading/error/empty states, and accessible interactions; verify language, theme, and narrow-screen behavior with `make e2e_test`.
- [ ] 3.3 Run `make elm_test`, `make rules_test`, `make e2e_test`, and `make test_openspec`; resolve all failures before marking the change complete.
