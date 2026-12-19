# Tasks

## 1. Frontend — Hive Name Emoji Support

- [x] 1.1 Verify `Hive.NewHiveValidation.validateNewHive` already accepts emoji names (no code change needed) — verify by running `make elm_test` and checking no regressions
- [x] 1.2 Verify `Update.Hive` rename flow (`UpdateRenameHiveInput` → `SubmitRenameHive`) passes emoji names through unchanged — verified in code (raw string passed to `jsUpdateHiveName`) and by automated E2E `e2e/cross-cutting/hive-name-emoji-colors.spec.js` (renaming a hive via detail settings to "Ul 🟢 zmieniony")
- [x] 1.3 Verify `Views/Modals.elm` new hive modal input accepts pasted emojis — verified by automated E2E `e2e/cross-cutting/hive-name-emoji-colors.spec.js` (creating "🔴 Mój ul" and "🔴🟡🟢 Ul testowy")
- [x] 1.4 Verify `Views/Modals.elm` rename hive modal input accepts pasted emojis — verified in code (`input[type="text"]` with raw `UpdateRenameHiveInput`, no filtering); detail rename input covered by the same E2E
- [x] 1.5 Verify `Hive.Snapshot.hiveSnapshotText` includes emojis in hive name — verify by running `make elm_test` and checking snapshot tests if any, or manual test

## 2. Frontend — Ulik (Mating Hive) Name Emoji Support

- [x] 2.1 Verify `Update.Ulik` create flow (`UpdateNewUlikName` → `SubmitCreateUlik`) passes emoji names through unchanged — verified in code (raw string passed to `jsCreateUlik`) and by automated E2E `e2e/cross-cutting/hive-name-emoji-colors.spec.js` (creating "🔵 Ulik testowy")
- [x] 2.2 Verify `Views/Modals.elm` new ulik modal input accepts pasted emojis — verified by automated E2E `e2e/cross-cutting/hive-name-emoji-colors.spec.js`
- [x] 2.3 Verify `Hive.Snapshot.ulikSnapshotText` includes emojis in ulik name — verified by unit test in `frontend/tests/HiveSnapshotTest.elm`

## 3. Testing

- [x] 3.1 Add Elm unit test for `Hive.NewHiveValidation.validateNewHive` with emoji names (🔴🟠🟡🟢🔵🟣) — verify `make elm_test` passes
- [x] 3.2 Add Elm unit test for `Hive.Snapshot.hiveSnapshotText` with emoji name — verify `make elm_test` passes
- [x] 3.3 Add Elm unit test for `Hive.Snapshot.ulikSnapshotText` with emoji name — verify `make elm_test` passes
- [x] 3.4 Run full test suite `make test_all` — verified all tests pass (elm_test 604/604, e2e_test 246/246, test_openspec 82/82)

## 4. Verification & Documentation

- [x] 4.1 Manual E2E verification: create hive with 🔴 name, rename to 🟢, verify in apiary list, hive detail, snapshot — covered by automated E2E `e2e/cross-cutting/hive-name-emoji-colors.spec.js` and Elm snapshot test
- [x] 4.2 Manual E2E verification: create ulik with 🔵 name, verify in mating apiary list, ulik detail, snapshot — covered by automated E2E `e2e/cross-cutting/hive-name-emoji-colors.spec.js` (list, detail, rename) and Elm snapshot test (`ulikSnapshotText`)
- [x] 4.3 Update CHANGELOG.md with entry for this feature — verify file updated
- [x] 4.4 Review README.md for any needed updates — added feature description under "Dostępne"

## Workflow follow-up

- [ ] Deploy to dev (`make deploy-dev`) for manual testing
- [ ] After successful dev testing, merge PR to main to trigger prod deploy
- [ ] Archive the change with `openspec archive`
