# Testing and CI

## Purpose
Ensures software quality through automated unit testing (Elm test), end-to-end testing (Playwright), and continuous integration on GitHub Actions.

## Requirements

### Requirement: Continuous Integration and Automated Tests
The project SHALL ensure software quality through automated Elm unit tests and Playwright end-to-end tests in CI. Each new or changed user-facing requirement SHALL have automated test coverage at the appropriate level.

#### Scenario: GitHub Actions CI Execution
- **WHEN** code is pushed or PR is opened on GitHub
- **THEN** GitHub Actions MUST execute the Elm and Playwright test suites and require them to pass.

#### Scenario: Test queen-rearing domain behavior
- **WHEN** the Elm unit test suite runs
- **THEN** it covers schedule date calculations, count validation, batch transition rules, urgency classification, and batch ordering

#### Scenario: Test navigation and apiary views end to end
- **WHEN** the Playwright end-to-end test suite runs
- **THEN** it covers menu visibility and operation, persisted independent feature settings, type-specific apiary lists and creation, and fallback navigation after disabling the current view

#### Scenario: Test queen-rearing workflows end to end
- **WHEN** the Playwright end-to-end test suite runs
- **THEN** it covers batch creation, resource reservation and release, completion through incubator and direct paths, zero accepted cells, and overdue and upcoming alerts

### Requirement: Firebase deployment after successful main CI
GitHub Actions SHALL deploy all Firebase resources configured in `firebase.json` after every required CI job succeeds for a push to `main`. The deployment SHALL NOT run for pull requests or pushes to other branches.

#### Scenario: Successful pipeline on main
- **WHEN** a commit is pushed to `main` and OpenSpec validation, Elm tests, build, E2E, coverage, and coverage badge publication all succeed
- **THEN** GitHub Actions builds the application and deploys Firebase Hosting, Firestore rules, and Firestore indexes configured in `firebase.json`
- **AND** deployment authenticates using the `FIREBASE_SERVICE_ACCOUNT` GitHub Actions secret or a configured federated service account identity
- **AND** the deployment targets the Firebase project configured for production (`beelog-4ec14`)

#### Scenario: CI job fails
- **WHEN** any required CI job fails for a push to `main`
- **THEN** the Firebase deployment job does not run
- **AND** no Firebase resource is changed by that workflow run

#### Scenario: Non-production trigger
- **WHEN** a pull request is opened or a commit is pushed to a branch other than `main`
- **THEN** the Firebase deployment job does not run

### Requirement: Comprehensive Test Coverage and Validation
The test suite SHALL cover all capabilities defined in `openspec/specs/` including commercial hives, mating apiaries, settings, NFC data, and continuous integration.

#### Scenario: E2E and Unit Test Execution
- **WHEN** test suites (`elm-test` and Playwright) are executed
- **THEN** all functional requirements across hives, mating apiaries, settings, and NFC/data MUST be verified and pass successfully.
