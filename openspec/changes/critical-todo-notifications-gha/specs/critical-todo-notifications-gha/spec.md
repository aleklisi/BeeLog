# Spec Delta: Powiadomienia o krytycznych zadaniach To-Do — Spark + GitHub Actions + FCM (`#TO_REVIEW`)

## Purpose

Zapewnić w 100% darmowe (plan Firebase Spark, bez karty i bez Cloud Functions) codzienne powiadomienia push FCM (oraz opcjonalnie e-mail) o krytycznych zadaniach To-Do, uruchamiane harmonogramem GitHub Actions z rygorystyczną prywatnością, opt-in i deduplikacją.

## ADDED Requirements

### Requirement: Opt-in notification preferences and FCM token management
The system SHALL keep push notifications disabled by default and never prompt for browser notification permission automatically on page load. In `Settings → Ogólne`, users SHALL be able to enable/disable Web Push notifications and choose critical task categories (`varroaStrips`, `queenHatching`, `pollenTrap`, `workFrame`). Denied or unsupported browser permissions SHALL display clear guidance in PL/EN without breaking the settings view.

#### Scenario: User enables push notifications
- **WHEN** a user explicitly toggles push notifications on and grants browser permission
- **THEN** the client lazily loads Firebase Messaging, registers an FCM token using the environment VAPID key, and stores the token and preferences under `users/{uid}/fcmTokens` and `users/{uid}/notificationPrefs`

#### Scenario: Browser permission is denied or unsupported
- **WHEN** a user tries to enable push notifications in a browser that denies permission or lacks Web Push support
- **THEN** the UI remains functional, explains why push cannot be enabled in PL/EN, and leaves `pushEnabled` disabled

### Requirement: Owner-only Firestore access for notification data
Firestore security rules SHALL allow reading and writing `users/{uid}/notificationPrefs/{docId}` and `users/{uid}/fcmTokens/{tokenId}` strictly by the authenticated owner (`request.auth.uid == uid`). Account deletion SHALL remove the user's notification preferences and tokens.

#### Scenario: Another user attempts to read or modify tokens
- **WHEN** an unauthenticated user or a different authenticated user attempts to read or write `users/{uid}/fcmTokens` or `notificationPrefs`
- **THEN** Firestore rules deny the request

### Requirement: Scheduled daily digest via GitHub Actions on Spark plan
The system SHALL provide a GitHub Actions workflow (`schedule` once daily + `workflow_dispatch` with `environment` and `dry_run`) executing a Node.js script that runs without Firebase Cloud Functions or Blaze billing, evaluates critical To-Do items (skipping inactive hives where `isActive == false`), sends a single concise FCM summary push per user linking to `/panel/todo`, and cleans up unregistered/invalid FCM tokens.

#### Scenario: Daily cron notifies only opted-in users with critical tasks
- **WHEN** the scheduled job runs and user A has `pushEnabled == true` with an overdue varroa strip task while user B has `pushEnabled == false` or zero critical tasks
- **THEN** only user A receives an FCM push notification containing the count and link to `/panel/todo`
- **AND** user A's `lastNotifiedDate` is updated to prevent duplicate sends on the same day

#### Scenario: Dry-run mode sends no notifications
- **WHEN** the script or workflow is executed with `dry_run=true`
- **THEN** no FCM messages or emails are sent and no `lastNotifiedDate` values are updated

#### Scenario: Stale token is automatically pruned
- **WHEN** FCM reports `registration-token-not-registered` or `invalid-registration-token` for a stored token
- **THEN** the script deletes that token document from `users/{uid}/fcmTokens`

### Requirement: Privacy-safe CI logging and optional email channel
The notification script SHALL log only aggregate counts (users checked, sent, skipped, pruned) without printing emails, FCM tokens, or hive note contents. An email channel SHALL remain optional and inactive unless external email secrets are configured in GitHub Actions.

#### Scenario: Running without email secrets configured
- **WHEN** the workflow runs with no email provider secrets configured
- **THEN** FCM push notifications continue to work normally and the email step is skipped without error
