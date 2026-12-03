# Tasks: Vertical Queen Rearing Work Calendar Layout

## 1. Vertical Calendar Layout

- [x] 1.1 Update the weekly calendar grid in `frontend/src/Views/QueenRearing.elm` (`qr-calendar-week-grid`) from horizontal responsive columns to a vertical stack (`flex flex-col gap-3 mt-4`) and verify the Elm frontend compiles and passes `make elm_test`.
- [x] 1.2 Update daily event containers in `frontend/src/Views/QueenRearing.elm` to stack events vertically (`flex flex-col gap-1.5`), remove redundant event button vertical margins (`my-1.5`), and compact day cards by removing `min-h-[160px]`; verify via `make elm_test` and visual/DOM layout checks.

## 2. Verification & Spec Sync

- [x] 2.1 Extend `e2e/queen-rearing.spec.js` to assert both vertical day stacking across all 7 days and vertical stacking of multiple events within the same day, and verify with `make e2e_test PLAYWRIGHT_ARGS="e2e/queen-rearing.spec.js"`.
- [x] 2.2 Run `make all_test` (`elm_test`, `e2e_test`, `test_openspec`) and confirm all checks pass.

## Workflow follow-up

- Sync the `queen-rearing` delta spec and archive `vertical-queen-rearing-work-calendar` with `openspec archive vertical-queen-rearing-work-calendar`.
- Update `CHANGELOG.md` with the completed OpenSpec change and run `make test_openspec`.
