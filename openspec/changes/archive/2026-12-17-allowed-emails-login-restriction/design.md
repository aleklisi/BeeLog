# Design

## Context

See `proposal.md` for the motivation and `specs/allowed-emails-login-restriction/spec.md` for access behavior. Firebase Auth supplies the signed-in identity; Firestore rules remain the enforcement boundary, while Elm uses the configuration and the user's own allowlist document to select the appropriate signed-in screen.

## Goals / Non-Goals

**Goals:** Enforce the allowlist for protected Firestore reads and writes, give the UI distinct allowed, denied, and configuration-error states, and preserve unauthenticated public views.

**Non-Goals:** Admin UI or CLI, Storage/Functions rules, email verification, and automatic allowlist updates.

## Decisions

- Store one document per normalized email (`trim` and lowercase) in `allowedEmails`; store the boolean switch at `config/accessControl.enabled` and the administrator contact email at `config/accessControl.admin`. Manual Firebase Console edits are the smallest administration surface and avoid client-side privilege escalation.
- Fail closed unless the configuration explicitly sets `enabled: false`. Missing/invalid configuration is a separate error state, so an operational mistake cannot silently grant access.
- Check the signed-in user's own allowlist document in the UI and enforce all protected data access in Firestore rules. Do not query or expose the full allowlist.
- Apply the restriction only to authenticated application data; keep public routes independent. Existing accounts must be provisioned before enabling the switch. The denied screen shows the exact Polish message with `config/accessControl.admin`, the signed-in email, and a sign-out button; missing `admin` falls back to a generic administrator-contact message.

## Risks / Trade-offs

- **Enabling before provisioning blocks existing users** → follow the migration checklist and verify an allowed and denied account before rollout.
- **A changed Google email no longer matches the stored key** → document manual allowlist maintenance when account email changes.
- **Rules and UI may disagree during rollout** → deploy rules and configuration deliberately; rules remain authoritative and deny on missing configuration.

## Migration Plan

1. Add normalized documents for every account that must retain access.
2. Create and validate `config/accessControl` with `enabled: true`.
3. Verify allowed, denied, configuration-error, and public unauthenticated cases.
4. If recovery is needed, set `enabled: false` explicitly while fixing the configuration.
