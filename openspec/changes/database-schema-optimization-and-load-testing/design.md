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

## Query inventory requiring optimization (verified 2026-12-10)

Source: `frontend/src/index.js`, `firestore.rules`, `firestore.indexes.json`. This inventory is the source of truth for the Q1–Q10 capabilities (`specs/database-schema-optimization/q1-…` … `q10-…`); line numbers may shift as implementation progresses.

| ID | Location | Current operation | Problem | Target |
|---|---|---|---|---|
| Q1 | `jsLoadApiaries` (`frontend/src/index.js:2448`) | `pasieczyska where(adminId == uid) orderBy(order)` via `onSnapshot`, no `limit`; fetches children and calls `persistSummary` when counters are missing | No page limit; reads all children and writes during the list read path | `limit(100)`; no child fetch and no writes in the read path; summary backfill in the migration script |
| Q2 | `jsLoadApiariesDetails` (`index.js:2496`), `fetchChildrenForApiary` (`index.js:2408`) | Full apiary `getDocs`, then unbounded `getDocs(hives where(apiaryId == id))` per apiary | Full collection scan for Todo and Performance views | `count`/`sum` aggregations or one page per view; otherwise a documented report exception |
| Q3 | `subscribeChildList` (`index.js:2597`) | `hives where(apiaryId == id) orderBy(order) limit(pageSize × page)` | Growing `limit` refetches the whole prefix on every “Show more” | First page `onSnapshot + limit(pageSize)`, later pages `getDocs(startAfter(lastDoc))`; stable `order` plus document cursor |
| Q4 | `sendChildListHasMore` (`index.js:2585`) | `getCountFromServer(hives where(apiaryId == id))` on every list emit | One extra aggregation read per emit, including single-document edits | `hasMore` from `hiveCount`/`ulikCount` or `snapshot.size == pageSize`; no aggregation per emit |
| Q5 | `subscribeNotes` (`index.js:3229`) | `hives/{id}/notes limit(pageSize × page)` without `orderBy` | Unstable page order, prefix refetch, and in-memory-only sorting | `orderBy(timestamp desc) + limit(pageSize)`; later pages via `startAfter` |
| Q6 | Notes counter (`index.js:3282`) | `getCountFromServer(notes)` on every list emit | One extra read per emit | `hasMore` from `snapshot.size == pageSize`; no aggregation per emit |
| Q7 | `jsSaveApiaryOrders` (`index.js:2519`), `jsSaveUlikOrders` (`index.js:2675`), `jsSaveHiveOrders` (`index.js:2957`) | `updateDoc` loop over every list element | N writes per reorder, including unchanged positions | Update only documents whose `order` changed (expected 1–3 writes) |
| Q8 | `persistHistory` (`index.js:298`), called from `jsUpdateUlikFull` (`index.js:2791`) | `setDoc(hives/{id}/history/{key})` for each new entry | Writes with no consumer; the history subcollection is never read | Remove subcollection writes; keep only the bounded history buffer in the ulik document |
| Q9 | `reloadQueenRearing` (`index.js:1550`) | Six `onSnapshot(where(userId == uid))` listeners without `limit`, outside `activeSubscriptions` | Listeners live from sign-in to sign-out and are not released on view change | `queen:<collection>` keys in `activeSubscriptions`; release on view change, sign-out, and account deletion; no duplicates |
| Q10 | `migrateLegacyQueenCollection` (`index.js:1536`) | Full `getDocs(users/{uid}/{collection})` plus `getDoc` per document on first view entry | One-time migration performs a scan and writes on the view-entry path | Migration through the `--dry-run` script; at most a bounded fallback in the app |

Out of scope: single-document `getDoc` calls (public profile, deep link, settings), the already bounded `publicProfiles(published, updatedAt) limit(100)` directory, the one-off account-deletion scan, and the load-test-only write latency probe.

## Risks / Trade-offs

- **Emulator timings do not represent network latency or production pricing** → Treat results as same-environment comparisons and state the environment in each report.
- **Denormalized ownership and counters can drift** → Update atomically, validate immutable ownership fields in rules, and provide consistency checks/recompute.
- **History buffering risks oversized documents** → Cap the summary buffer, keep complete history separately, and test document size and legacy decoding.
