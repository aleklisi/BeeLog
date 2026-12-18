# Design

## Context

See `proposal.md` and the delta spec. Current BeeLog deployments use one shared Firebase project and default build/deploy targets; client-specific Firebase settings are injected at Vite build time.

## Goals / Non-Goals

**Goals:** support repeatable client builds and isolated Firebase projects without maintaining client code forks.

**Non-Goals:** automatically provision Firebase projects, migrate tenant data, prescribe a universal backup retention policy, or support arbitrary hosting providers.

## Decisions

- **Retain the shared project as the default.** Client-specific builds require explicit non-empty Firebase configuration and fail fast; existing defaults remain for current deployment behavior.
- **Use Vite modes and explicit Make variables.** `MODE` selects `.env.<mode>` and `TARGET` selects a Firebase project/alias. Keep the current full test/build dependency for deployment and add `SKIP_TESTS=1` only as an explicit emergency override with visible confirmation/documentation.
- **Commit placeholder examples only.** Keep real `.env` files ignored; commit `.env.example` and `.env.client-example.example` with non-secret placeholders. `client-example` remains fictional and is used only to verify build wiring.
- **Do not invent Firebase aliases for projects that do not exist.** Add `dev` and `prod` aliases only when corresponding projects are provisioned; document the intended mapping in the example.
- **Limit branding overrides to app identity surfaces.** `VITE_APP_NAME` changes the browser/PWA title and app header. Feature names and shared documentation remain BeeLog terminology.
- **Use Firebase Hosting for custom domains and preview channels by default.** Per-client isolation means a separate Firebase project and its own Auth, Firestore, rules, indexes, and allowlist. Preview channels are the default review environment; a permanent staging project is client-specific.
- **Leave backup retention to each operator.** Document export/restore mechanics and require an operator-defined bucket and retention period rather than committing a universal policy.

## Risks / Trade-offs

- **Vite variables are public in built assets** → Store only Firebase web configuration and branding there; never put privileged credentials in `VITE_*` values.
- **A wrong project target can deploy data/code to the wrong tenant** → Require explicit target selection for client deployment and show the selected target in command output/documentation.
- **Emergency test bypass can reduce deployment confidence** → Keep tests on by default and make bypass explicit and exceptional.
- **Client project settings differ** → Verify each client build against a fictional example and document a per-client deployment checklist.
