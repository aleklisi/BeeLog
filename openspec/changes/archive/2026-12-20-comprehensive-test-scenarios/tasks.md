# Tasks: Comprehensive Test Scenarios

- [x] Implement test coverage collection script/command <!-- id: 0 -->
- [ ] Implement Playwright E2E test scenarios for auth, settings, hiving, and navigation <!-- id: 1 -->
  - [x] Add `e2e/todo.spec.js` covering Todo view items across modules (hives, mating hives, queen rearing), critical/warning badge count, direct navigation from Todo items, and empty state
  - [ ] Expand `e2e/cross-cutting/form-validation.spec.js` with empty/invalid name validation (apiary, commercial hive, mating hive), queen rearing invalid counts (e.g. emerged > accepted, negative values), and modal form preservation on validation errors
  - [ ] Expand `e2e/views/commercial/hive-notes.spec.js` with full manual note CRUD (create, edit, delete + reload persistence), commercial hive queen configuration, and commercial hive NFC deep link routing
  - [ ] Expand `e2e/views/login/login.spec.js` with schedule threshold changes affecting computed dates
  - [x] Expand `e2e/views/public/landing.spec.js` and `e2e/views/public/profile.spec.js` with unauthenticated landing page (`/`) navigation to `/login` and `/nasze-pasieki` and invalid slug/unknown route fallback — **already covered**
- [ ] Implement Elm unit test scenarios for decoders, logic, and history <!-- id: 2 -->
  - [x] **NOT NEEDED:** Add `frontend/tests/TodoRulesTest.elm` — **already comprehensively covered in `TodoTest.elm`**
  - [x] **NOT NEEDED:** Add `frontend/tests/PublicRoutesTest.elm` — **already comprehensively covered in `RouteTest.elm`**
  - [ ] Expand `frontend/tests/ApiaryTest.elm` with `parseDate` edge cases, `Note`/`Korpus` decoders with null/missing fields, and `applyUlikTransition`/`evaluateUlikDateTransitions` boundary cases
- [ ] Run and verify all tests successfully in local and CI environments <!-- id: 3 -->