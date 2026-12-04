# Design

## Context

See `proposal.md` and `specs/apiary-nfc-link/spec.md`. Existing hive deep links and NFC button styles provide patterns. Web NFC is not available in every browser, and all stored values must remain safe as links or tag identifiers without automatically navigating to external content.

## Goals / Non-Goals

**Goals:** Add apiary-specific link editing, explicit persistence, NFC read/write where supported, and app deep-link handling consistent with existing hive links.

**Non-Goals:** New npm dependencies, automatic external navigation, publishing an apiary URL, or changing ownership/security policy.

## Decisions

- Store `nfcLink` as a string, decoding an absent Firestore field to `""`. Derive `baseUrl + '#apiary/' + apiary.id` for display, but persist only after an explicit user action; clearing persists an empty string.
- Trim before comparison and storage. Enforce exact, case-sensitive uniqueness among the current user's apiaries; collisions with other NFC entities produce a warning only.
- Handle `#apiary/{id}` in the JS hash bridge and Elm initialization/hash update paths using a pending deep-link state, matching existing hive behavior.
- Read the first supported NFC `url` or `text` record. Ignore unsupported record types with a clear message. Skip a separate “open” action in MVP; retain copy and scan/write actions.
- Use `Ui.Nfc` styling and existing owner Firestore rules. Do not expose this private link in public profile or directory data.

## Risks / Trade-offs

- **Web NFC support is browser/device dependent** → preserve manual input/copy and show an explicit unsupported state.
- **A deep link may arrive before authentication/data loading** → retain it as pending and resume after the apiary list loads.
- **Case-sensitive URLs can look like duplicates** → document exact comparison semantics and test trim-only normalization.
