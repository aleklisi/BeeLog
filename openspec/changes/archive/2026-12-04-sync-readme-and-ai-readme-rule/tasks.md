# Tasks

## 1. Audit README sources

- [x] 1.1 Compare the current README claims with `Makefile`, `package.json`, `vite.config.mjs`, `src/firebase.js`, `firebase.json`, CI workflows, and current specs; record which claims must change and verify each proposed command and environment variable has a source.
- [x] 1.2 Inventory available and planned features and their existing `docs/features/` and OpenSpec links; verify every link target before including it in README.

## 2. Update the README

- [x] 2.1 Rewrite `README.md` in Polish with all required sections in the specified order; verify each section exists and descriptions reflect the audited current state.
- [x] 2.2 Keep feature descriptions concise, distinguish planned features, and link to confirmed documentation/spec paths; manually check all internal README links because `make docs_check` is unavailable.
- [x] 2.3 Ensure README contains no secrets or dated change history and remains near the 150–200 line target; verify by reviewing the final README.

## 3. Add the AI maintenance rule

- [x] 3.1 Add the README review, update triggers, README-worthy categories, and explicit no-update completion note to `AGENTS.md`; verify each behavior is stated clearly and matches the spec.
- [x] 3.2 Review the final README and `AGENTS.md` together for consistent responsibilities and verify the README links to `docs/README.md` when that file exists.

## 4. Validate the change

- [x] 4.1 Run `make test_openspec` and resolve any OpenSpec validation failures.
- [x] 4.2 Review the final diff to confirm implementation changes stay within the agreed documentation scope and no README claim is unsupported by its source.
