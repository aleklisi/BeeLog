# Proposal: Comprehensive Test Scenarios

## Why
Establish robust test coverage across all features, including Playwright E2E scenarios, Elm unit tests, and summary test coverage reporting.

## What Changes
- **✅ Done:** Add summary test coverage collection (`dodaj test cover`) — implemented via `elm-coverage` in CI (`.github/workflows/coverage.yml`).
- **🟡 In Progress / Partially Done:** Implement comprehensive Playwright E2E test scenarios for authentication, settings, commercial apiaries (including full note CRUD, hive queen config, and NFC deep links), summaries, moving uliks, advanced mating apiaries, dark mode / responsiveness, Todo view & navigation, public landing/profile fallback routes, and expanded form validation.
- **🟡 In Progress / Partially Done:** Implement Elm unit test scenarios for robust decoders, user settings, short labels, korpus editor logic, date calculation/parsing (`parseDate`), history limiting, Todo rules (`Todo.Rules`), and public route resolution (`PublicRoutes`).

## Current State (as of 2026-12-17)

### ✅ Already Implemented - E2E Tests
- `e2e/views/todo/todo.spec.js` — Todo view items across modules (hives, mating hives, queen rearing), critical/warning badge count, direct navigation from Todo items, empty state
- `e2e/cross-cutting/form-validation.spec.js` — Form cancellation discards data; needs expansion for validation error cases
- `e2e/views/commercial/hive-notes.spec.js` — Commercial hive notes CRUD (create via speech, tag-based todo integration), todo tag workflow
- `e2e/views/login/login.spec.js` — Login view, logout flow verification (returns to landing, clears protected UI)
- `e2e/views/public/landing.spec.js` — Landing page sections, login entry, unknown slug fallback, unknown hash route fallback
- `e2e/views/public/profile.spec.js` — Public profile Markdown rendering, sanitization, unpublished profile hiding
- `e2e/cross-cutting/responsive.spec.js` — Dark mode / responsiveness
- `e2e/cross-cutting/main-navigation.spec.js` — Navigation
- Many other E2E files covering commercial hives, mating apiaries, queen rearing, settings, etc.

### ✅ Already Implemented - Elm Unit Tests
- `frontend/tests/TodoTest.elm` — Comprehensive `Todo.Rules` coverage (all rule categories, deduplication, 200-item cap, sorting, grouping, badge counts, PL/EN localization, time categories, missing-date edge cases)
- `frontend/tests/RouteTest.elm` — Public route resolution (`Landing`, `Login`, `PublicDirectory`, `PublicProfile`, invalid slugs, nested paths, round-trip)
- `frontend/tests/ApiaryTest.elm` — Decoders (Queen, Hive, Apiary, Ulik), date addition (`addDaysToDateString`), user settings decoder, Ulik history/state labels, Korpus editor logic
- Many other Elm test files covering Varroa, Pollen, QueenRearing, Navigation, Settings, etc.

### 🟡 Needs Expansion / Not Yet Implemented

#### E2E Tests to Expand
1. **`e2e/cross-cutting/form-validation.spec.js`** — Add:
   - Empty/invalid name validation (apiary, commercial hive, mating hive)
   - Queen rearing invalid counts (emerged > accepted, negative values)
   - Modal form preservation on validation errors

2. **`e2e/views/commercial/`** — Add:
   - Full manual note CRUD (create, edit, delete + reload persistence) — currently only speech dictation and todo-tag workflow covered
   - Commercial hive queen configuration (queen color, number, opalit)
   - Commercial hive NFC deep link routing

3. **`e2e/views/login/login.spec.js`** — Add:
   - Schedule threshold changes affecting computed dates (varroa treatment thresholds, etc.)

3. **`e2e/views/public/`** — Already well covered (landing, profile, directory)

#### Elm Unit Tests to Add
1. **`frontend/tests/TodoRulesTest.elm`** — Not needed; `TodoTest.elm` already covers all `Todo.Rules` scenarios comprehensively.

2. **`frontend/tests/PublicRoutesTest.elm`** — Not needed; `RouteTest.elm` already covers public route resolution comprehensively.

3. **`frontend/tests/ApiaryTest.elm`** — Expand with:
   - `parseDate` edge cases (not currently tested; `addDaysToDateString` is tested)
   - `Note`/`Korpus` decoders with null/missing fields
   - `applyUlikTransition`/`evaluateUlikDateTransitions` boundary cases

## Capabilities

### Modified Capabilities
- `testing-and-ci`: Comprehensive E2E test suite and Elm unit test suites.

## Impact
`e2e/*.spec.js` (including `e2e/cross-cutting/form-validation.spec.js`, `e2e/views/commercial/*.spec.js`, `e2e/views/login/login.spec.js`, `e2e/views/public/*.spec.js`), `frontend/tests/*.elm` (including `ApiaryTest.elm`, `TodoTest.elm`, `RouteTest.elm`), CI configuration.