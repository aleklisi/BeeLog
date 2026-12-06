# Proposal: Comprehensive Test Scenarios

## Why
Establish robust test coverage across all features, including Playwright E2E scenarios, Elm unit tests, and summary test coverage reporting.

## What Changes
- Add summary test coverage collection (`dodaj test cover`).
- Implement comprehensive Playwright E2E test scenarios for authentication, settings, commercial apiaries (including full note CRUD, hive queen config, and NFC deep links), summaries, moving uliks, advanced mating apiaries, dark mode / responsiveness, Todo view & navigation, public landing/profile fallback routes, and expanded form validation.
- Implement Elm unit test scenarios for robust decoders, user settings, short labels, korpus editor logic, date calculation/parsing (`parseDate`), history limiting, Todo rules (`Todo.Rules`), and public route resolution (`PublicRoutes`).

## Capabilities

### Modified Capabilities
- `testing-and-ci`: Comprehensive E2E test suite and Elm unit test suites.

## Impact
`e2e/*.spec.js` (including `e2e/todo.spec.js`, `e2e/form-validation.spec.js`, `e2e/commercial-apiaries.spec.js`, `e2e/login-and-settings.spec.js`, `e2e/public-profiles.spec.js`), `frontend/tests/*.elm` (including `ApiaryTest.elm`, `TodoRulesTest.elm`, `PublicRoutesTest.elm`), CI configuration.
