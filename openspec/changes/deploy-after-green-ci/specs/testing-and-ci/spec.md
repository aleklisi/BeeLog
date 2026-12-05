# Spec Delta

## ADDED Requirements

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
