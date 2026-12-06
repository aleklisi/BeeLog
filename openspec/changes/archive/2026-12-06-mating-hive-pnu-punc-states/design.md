# Design

## Context

See proposal.md — Why. The current state machine lives in `frontend/src/Types/Core.elm` (`UlikState`), with string conversions in `frontend/src/Types/Helpers.elm`, manual transition buttons in `frontend/src/Views/UlikDetail.elm`, date-driven attention rules in `frontend/src/Views/Trutowisko.elm`, and the `TransitionUlikState` handler in `frontend/src/Main.elm`. The app already carries `model.currentDate` (set by `CurrentDateReceived`) and per-hive `expectedHatchDate` / `expectedMatingDate`, so the data needed for date-driven transitions is present. All transitions today are manual and persisted to Firestore with a history entry.

## Goals / Non-Goals

**Goals:**
- Introduce `(PNU)` and `(PUNC)` as first-class persisted states with full history, i18n, colors, counts, and decoder support.
- Drive entry into `(PNU)`/`(PUNC)` automatically from `currentDate` and the expected dates, reusing the existing transition/persistence path so history and Firestore stay consistent.
- Preserve every existing manual transition.

**Non-Goals:**
- No change to how `expectedHatchDate` / `expectedMatingDate` are computed or configured.
- No new user-facing settings or configuration.
- No data migration of existing hives (they simply transition forward on the next evaluation).

## Decisions

### 1. State representation
Add `PotentiallyUnmated` and `PotentiallyMatedLaying` constructors to `UlikState`, with string codes `pnu` and `punc` (matching the existing snake/lower convention). Extend `ulikStateToString`, `ulikStateLabel` (`(PNU) Potencjalnie nieunasienniona`, `(PUNC) Potencjalnie unasieniona czerwiąca`), `ulikStateFromString` (accept `pnu`/`punc` plus numeric codes `5`/`6`), and `ulikStateShortLabel` (`(PNU)`, `(PUNC)`). Unknown strings still fall back to `Bezmatek`, preserving current behavior.

### 2. Automatic transition mechanism (persisted, not derived)
Entry into `(PNU)`/`(PUNC)` is a real state change, not a computed view, because the spec requires a history entry and Firestore persistence. Reuse the existing transition path: extract the body of the `TransitionUlikState` handler into a shared helper that produces the updated hive + history entry, then call it both from the manual `TransitionUlikState` message and from a new date-evaluation pass.
- Trigger point: run the evaluation whenever `CurrentDateReceived` updates `model.currentDate` and after the hive list is (re)loaded, so overdue hives advance on load and on date change.
- Algorithm: for each hive, first apply `M → PNU` when `currentDate >= expectedHatchDate`; then apply `→ PUNC` when `currentDate >= expectedMatingDate` and the hive is in `N`, `M`, or `PNU`. Apply in that order and repeat until no further transition applies, so an `M` hive with both dates past lands in `PUNC` (via `PNU`). Each applied transition appends one history entry, so the chain is auditable.
- Only forward transitions are applied; `(PNU)`/`(PUNC)` are not reset states, so queen and dates are retained (extend the `isReset` check to exclude them).
- Alternatives considered: (a) derive `(PNU)`/`(PUNC)` purely for display — rejected because history/persistence are required; (b) a background timer — rejected as unnecessary since `currentDate` already refreshes.

### 3. Manual transitions from the new states
In `UlikDetail.elm`, add cases:
- `(PNU)` → buttons mirroring `(N)` (`UNC`, `Bezmatek`, `PustyUlik`, optional `Zaopalitkuj`) plus a confirm button to `(N)`.
- `(PUNC)` → buttons mirroring `(UNC)` (`Bezmatek`, `PustyUlik`, optional `Zaopalitkuj`) plus a confirm button to `(UNC)`.
Existing `(M)` and `(N)` manual buttons stay unchanged.

### 4. Attention rules interplay
Extend `attentionReasons` in `Trutowisko.elm` so `(PNU)` is treated like `matka_wygryziona` (expected-mating overdue and 30-day insemination deadline alerts) and `(PUNC)` is treated like `matka_czerwi` (no overdue alert). The `Matecznik` expected-emergence alert is unchanged. This keeps the existing "requires attention" and "only requiring action" filters coherent without new rules.

### 5. Counts and CSV
Add `PNU`/`PUNC` counts to `ApiaryList.elm` and `Performance.elm`. In `Performance.elm` the CSV header row enumerates `B / M / N / UNC / P`; extend it with `PNU / PUNC` and keep the distribution legend in sync. This is a **breaking** change for external CSV consumers, called out in the proposal.

### 6. Colors and i18n
Add distinct `statusColors` entries: `(PNU)` an amber tone distinct from `(N)`'s `#d4ac0d`, `(PUNC)` a teal tone distinct from `(UNC)`'s `#27ae60`, both with readable contrast in light/dark. Add PL/EN labels in `I18n.elm` and any new button strings. Update the `ui-theme-colors` requirement enumeration accordingly.

## Risks / Trade-offs
- [Automatic transitions mutate persisted data on load] → Keep them idempotent and forward-only; re-evaluation is a no-op once in `(PNU)`/`(PUNC)` past the relevant date.
- [CSV column change breaks consumers] → Document as BREAKING; keep column order append-only (add `PNU`, `PUNC` after existing columns).
- [Color similarity between `(N)`/`(PNU)` and `(UNC)`/`(PUNC)`] → Choose clearly separated hues and verify contrast; rely on labels, not color alone.
- [Double history entries when both dates are past] → Acceptable and desired for auditability; each step is a distinct, timestamped transition.

## Migration Plan
No data migration. Existing hives advance automatically on the next date evaluation. Rollback is reverting the code; hives already moved to `(PNU)`/`(PUNC)` remain valid because the decoder change is backward/forward compatible only after deploy — if rolling back, map `pnu`/`punc` to `Bezmatek` via the existing fallback until the code is restored.