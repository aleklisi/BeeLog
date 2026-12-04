# Design

## Context

See `proposal.md` and `specs/apiary-nfc-link/spec.md`. Existing hive deep links and NFC button styles provide patterns. Web NFC is not available in every browser, and all stored values must remain safe as links or tag identifiers without automatically navigating to external content.

## Goals / Non-Goals

**Goals:** Show a deterministic, read-only apiary deep link, support copying and writing it to an NFC tag, and handle app deep links consistently with existing hive links.

**Non-Goals:** New npm dependencies, automatic external navigation, publishing an apiary URL, or changing ownership/security policy.

## Decisions

- Derive `nfcLink` as `baseUrl + '#apiary/' + apiary.id`; never persist or accept a custom apiary link. Ignore legacy stored `nfcLink` values.
- Handle `#apiary/{id}` in the JS hash bridge and Elm initialization/hash update paths using a pending deep-link state, matching existing hive behavior.
- Allow copying the generated link and writing that link to a tag where Web NFC is supported. Do not read tag contents into apiary state. Skip a separate “open” action in MVP.
- Use `Ui.Nfc` styling and existing owner Firestore rules. Do not expose this private link in public profile or directory data.

## Risks / Trade-offs

- **Web NFC support is browser/device dependent** → preserve copy and show an explicit unsupported state.
- **A deep link may arrive before authentication/data loading** → retain it as pending and resume after the apiary list loads.
- **Legacy documents may contain a custom link** → ignore it in the application and generate the link from the apiary id.
