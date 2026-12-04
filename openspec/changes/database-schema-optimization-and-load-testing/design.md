# Design

## Context

See `proposal.md` and the delta spec for the two-phase Firestore optimization. The application uses Firestore with Elm decoders, JavaScript data access, security rules, and emulator-backed tests.

## Goals / Non-Goals

**Goals:** establish a reproducible emulator baseline, improve list query scale and access checks, then compare the same deterministic workloads after changes.

**Non-Goals:** migrate production data, replace Firestore, or establish absolute production latency from emulator measurements.

## Decisions

- **Measure before changing schema.** Seed deterministic emulator profiles, capture baseline and environment metadata, then repeat against the same seed. This avoids speculative optimization; direct production benchmarking is excluded.
- **Keep collections top-level and move detail off list reads.** Retain existing collection families; keep list summaries in documents and load full history on demand. For ulik history, use a recent-entry buffer (initially 20–40, finalized from baseline document size/read patterns) with complete older history in a subcollection. Existing notes remain in their current subcollection; moving them into summary documents adds write contention without a demonstrated benefit.
- **Keep counters internal initially.** Maintain `hiveCount`/`ulikCount` transactionally for efficient queries, but do not add visible UI absent a product requirement.
- **Use an explicit repeatable benchmark environment.** Document Chromium with 4× CPU slowdown and a constrained 4G profile as the comparison setup; report emulator limitations. Report Firestore reads/writes, not dollar estimates, which depend on changing pricing and deployment conditions.
- **Preserve ownership vocabulary by collection.** Apiary children carry `apiaryId` and `adminId`/`ownerUid`; queen-rearing collections retain their current `userId` ownership because they are not apiary children.
- **Use emulator only for generated load tests.** Do not create staging resources or run a migration in this change. A future production-like run requires a separate operational decision.
- **Register and clean up listeners at view boundaries.** Use stable query keys and unsubscribe on view changes, sign-out, and account deletion; avoid creating subscriptions from repeated render paths.
- **Add `make load_test` without extending the default suite.** Its longer runtime and synthetic data make explicit opt-in preferable.

## Risks / Trade-offs

- **Emulator timings do not represent network latency or production pricing** → Treat results as same-environment comparisons and state the environment in each report.
- **Denormalized ownership and counters can drift** → Update atomically, validate immutable ownership fields in rules, and provide consistency checks/recompute.
- **History buffering risks oversized documents** → Cap the summary buffer, keep complete history separately, and test document size and legacy decoding.
