# Tasks: Comprehensive Test Scenarios

- [x] Implement test coverage collection script/command <!-- id: 0 -->
- [ ] Implement Playwright E2E test scenarios for auth, settings, hiving, and navigation <!-- id: 1 -->
  - [ ] Add `e2e/todo.spec.js` covering Todo view items across modules (hives, mating hives, queen rearing), critical/warning badge count, direct navigation from Todo items, and empty state
  - [ ] Expand `e2e/form-validation.spec.js` with empty/invalid name validation (apiary, commercial hive, mating hive), queen rearing invalid counts (e.g. emerged > accepted, negative values), and modal form preservation on validation errors
  - [ ] Expand `e2e/commercial-apiaries.spec.js` with full manual note CRUD (create, edit, delete + reload persistence), commercial hive queen configuration, and commercial hive NFC deep link routing
  - [ ] Expand `e2e/login-and-settings.spec.js` with logout flow verification (returning to login view and clearing protected UI) and schedule threshold changes affecting computed dates
  - [ ] Expand `e2e/public-profiles.spec.js` with unauthenticated landing page (`/`) navigation to `/login` and `/nasze-pasieki` and invalid slug/unknown route fallback
- [ ] Implement Elm unit test scenarios for decoders, logic, and history <!-- id: 2 -->
  - [ ] Add `frontend/tests/TodoRulesTest.elm` covering `Todo.Rules.todoItems` (hive/ulik/queen-rearing rules, deduplication, severity + dueDate sorting, 200-item cap), `todoCriticalWarningCount`, PL/EN localization, and missing-date edge cases
  - [ ] Add `frontend/tests/PublicRoutesTest.elm` covering `PublicRoutes.normalizePath` and `PublicRoutes.resolve` (`/`, `/login`, `/nasze-pasieki`, valid profile slugs, invalid slugs, nested paths)
  - [ ] Expand `frontend/tests/ApiaryTest.elm` with `parseDate` edge cases, `Note`/`Korpus` decoders with null/missing fields, and `applyUlikTransition`/`evaluateUlikDateTransitions` boundary cases
- [ ] Run and verify all tests successfully in local and CI environments <!-- id: 3 -->
