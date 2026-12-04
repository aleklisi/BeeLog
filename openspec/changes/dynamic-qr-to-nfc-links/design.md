# Design

## Context

See `proposal.md` and `specs/dynamic-qr-nfc-mapping/spec.md`. The app uses hash-based Elm navigation behind Firebase Hosting, and NFC-capable resources already have canonical internal routes. Public QR resolution must work before the main app is initialized.

## Goals / Non-Goals

**Goals:** make printed QR codes reusable by changing their destination while keeping public resolution small and access-controlled.

**Non-Goals:** scan analytics, server functions, external QR services, or permanent deletion in the first version.

## Decisions

- **Use an opaque 7-character Crockford Base32 code.** Generate with Web Crypto and rejection sampling, retry document-create collisions up to five times. Seven characters is the recorded MVP choice; no personally identifying or target data is encoded in the code.
- **Keep mapping records in `qrMappings/{code}`.** Resolve one active mapping with `get`, never public `list`; allow owners to list their own active and inactive records. Deactivation is reversible and permanent deletion is excluded.
- **Allow destination changes among supported owner resources.** Validate resource ownership before updating target fields. `targetType` may be read publicly because it is needed to route and reveals only the resource category; expose no owner identity or private fields.
- **Resolve before Elm startup on the Firebase Hosting root path.** Keep the short link as `origin + '/q/{code}'`, load the mapping, then replace browser history with the canonical target. Explicitly notify Elm after replacing the hash because `replaceState` emits no `hashchange`. Per-client deployments use a client domain at the root; hosting below an additional URL prefix is outside this change.
- **Validate canonical destination paths.** Accept only enumerated internal routes; never redirect to arbitrary URLs. A missing, inactive, malformed, or unavailable mapping produces a localized recovery view.
- **Reuse the shared QR renderer when present.** Coordinate with `apiary-offer-and-promo-materials`; if its utility is unavailable at implementation time, extract a shared helper rather than duplicate QR encoding logic.

## Risks / Trade-offs

- **Public codes can be guessed** → Use cryptographically random codes with sufficient entropy and expose only a single active mapping read.
- **Rules cannot fully validate arbitrary route semantics** → Restrict route forms in client code and enforce owner/immutability constraints in Firestore rules.
- **A later subpath deployment would need different short-link routing** → Keep client deployments on root custom domains in this change; add base-path routing only with a future requirement for prefix hosting.
