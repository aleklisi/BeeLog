# Tasks

## 1. Navigation Model

- [x] 1.1 Add `viewHistory : List ViewState` to `Model` and initialize it to `[]` in `Main.init` - verify: `frontend/src/Types/Core.elm` and `Main.elm` compile
- [x] 1.2 Add `NavigateBack ViewState` to `Msg` - verify: message type compiles
- [x] 1.3 Extract the existing `NavigateTo` logic into a navigation helper with `RecordView`, `KeepHistory`, and `ReplaceCurrent` modes - verify: `NavigateTo` behavior is unchanged apart from history recording
- [x] 1.4 Record only authenticated views, cap history at 20 entries, and skip duplicates of the current view - verify: unit tests cover duplicate and public/login cases

## 2. Back Controls

- [x] 2.1 Replace `NavigateTo` with `NavigateBack` in `Views/UlikDetail.elm`, `Views/HiveDetail.elm`, `Views/Trutowisko.elm`, and `Views/PasieczyskoTowarowe.elm` - verify: fallbacks use `UlikListView`/`HiveListView` or `ApiariesView` as before
- [x] 2.2 Replace `NavigateTo` with `NavigateBack` in `Views/Todo.elm`, `Views/Settings.elm`, and `Views/Performance.elm` - verify: existing fallback is `ApiariesView`
- [x] 2.3 Replace `NavigateTo` with `NavigateBack` in `Views/QueenRearing.elm` and `Views/QueenRearingResources.elm` - verify: batch returns to `QueenRearingView`, resource detail returns to `QueenRearingResourcesView`
- [x] 2.4 Remove `todoReturnView` and `performanceReturnView` from `Model`, `Main.init`, and all view expressions - verify: no remaining references; `elm make` succeeds

## 3. Fallbacks and Redirects

- [x] 3.1 Keep the NFC/deep-link fallbacks based on the object's actual apiary in `HiveDetail.elm` and `UlikDetail.elm` - verify: E2E test 16 in `mating-apiaries.spec.js` still passes
- [x] 3.2 Replace the current history entry in `SubmitMoveUlik` instead of pushing the detail - verify: back after a move returns to Apiaries, never to the moved hive detail
- [x] 3.3 Drop one history entry when deleting an open rearing batch or queen-rearing resource - verify: back after deletion skips the deleted detail
- [x] 3.4 Clear history on sign-in, sign-out, and when any optional module is disabled - verify: unit tests for sign-out and module disable

## 4. Performance Entry

- [x] 4.1 Record the current view when `OpenPerformance` switches to `PerformanceView` - verify: Performance opened from a trutowisko returns to that trutowisko
- [x] 4.2 Keep the Performance fallback at `ApiariesView` when history is empty - verify: Performance opened from the menu returns to Apiaries

## 5. Tests

- [x] 5.1 Add `frontend/tests/NavigationTest.elm` covering forward recording, back popping, empty-history fallback, duplicate suppression, public/login exclusion, sign-out reset, and module-disable reset - verify: `make elm_test` passes
- [x] 5.2 Add an E2E test that opens a trutowisko from Mating Apiaries, enters the projection, and verifies back returns to Mating Apiaries rather than Apiaries - verify: `make e2e_test` passes
- [x] 5.3 Add an E2E test that opens Settings and Performance from inside a projection and verifies back returns to that projection - verify: `make e2e_test` passes
- [x] 5.4 Update existing E2E expectations only where the previous broken destination was asserted - verify: no test relies on the old hardcoded parent

## 6. Verification & Polish

- [x] 6.1 Run `make elm_test`, `make build`, and `make test_openspec` - verify: all pass
- [x] 6.2 Run the full suite `make all_test` - verify: all tests pass
- [x] 6.3 Manual check on mobile-width viewport and in dark mode that back controls remain visible, reachable, and unchanged visually - verify: no layout regression

## Workflow follow-up

- Archive the change after implementation and review are complete.
- Append the change to `CHANGELOG.md`.
- Review `README.md`; update only if user-visible navigation behavior is described there.
