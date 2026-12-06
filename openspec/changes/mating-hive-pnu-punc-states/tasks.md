# Tasks

## 1. State model and conversions

- [ ] 1.1 Add `PotentiallyUnmated` and `PotentiallyMatedLaying` to `UlikState` in `frontend/src/Types/Core.elm` and verify the project compiles with `make elm_test`.
- [ ] 1.2 Extend `ulikStateToString`, `ulikStateLabel`, `ulikStateFromString` (accept `pnu`/`punc` and numeric `5`/`6`, keep `Bezmatek` fallback), and `ulikStateShortLabel` in `frontend/src/Types/Helpers.elm`; add unit tests covering round-trip and unknown-value fallback and verify with `make elm_test`.
- [ ] 1.3 Add `PNU`/`PUNC` cases to `statusColors` in `frontend/src/Views/UlikDetail.elm` with distinct, high-contrast colors and verify the badge renders in light and dark via `make e2e_test`.

## 2. Automatic date-driven transitions

- [ ] 2.1 Extract the `TransitionUlikState` body in `frontend/src/Main.elm` into a shared helper that returns the updated hive plus history entry, excluding `(PNU)`/`(PUNC)` from the reset check, and verify existing transition tests still pass with `make elm_test`.
- [ ] 2.2 Add a date-evaluation pass that applies `M → PNU` when `currentDate >= expectedHatchDate` and `→ PUNC` when `currentDate >= expectedMatingDate` from `N`/`M`/`PNU`, repeating until stable, triggered on `CurrentDateReceived` and after hive load; add unit tests for single-date, both-dates-past (chain to `PUNC`), and not-yet-due cases and verify with `make elm_test`.
- [ ] 2.3 Verify each automatic transition appends exactly one timestamped history entry and persists the new state, and document the behavior in `docs/` if a mating-hive doc exists; verify with `make elm_test`.

## 3. Manual transitions and attention rules

- [ ] 3.1 Add `(PNU)` and `(PUNC)` button cases in `frontend/src/Views/UlikDetail.elm` mirroring `(N)`/`(UNC)` plus confirm-to-`(N)`/`(UNC)` actions, keeping existing `(M)`/`(N)` buttons; add PL/EN strings in `frontend/src/I18n.elm` and verify the flows with `make e2e_test`.
- [ ] 3.2 Extend `attentionReasons` in `frontend/src/Views/Trutowisko.elm` so `(PNU)` behaves like `matka_wygryziona` and `(PUNC)` like `matka_czerwi`; add unit tests for the action-only filter and 30-day deadline and verify with `make elm_test`.

## 4. Counts, performance, and i18n

- [ ] 4.1 Add `PNU`/`PUNC` counts to `frontend/src/Views/ApiaryList.elm` and `frontend/src/Performance.elm`, extend the CSV header and distribution legend append-only, and verify counts and CSV columns with `make elm_test`.
- [ ] 4.2 Add PL/EN labels for the new states and buttons in `frontend/src/I18n.elm` and verify no missing translations render by exercising the mating-hive views with `make e2e_test`.

## 5. Integration verification

- [ ] 5.1 Add an E2E scenario that drives a hive from `(M)` past its hatching date into `(PNU)`, confirms `(N)`, then past the mating date into `(PUNC)`, and confirms `(UNC)`; verify with `make e2e_test`.
- [ ] 5.2 Run `make test_openspec`, `make elm_test`, and `make e2e_test`; verify the new states, transitions, colors, counts, and translations pass.