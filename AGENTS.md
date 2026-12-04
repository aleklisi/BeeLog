# Repository instructions

## Running tests

- Always run tests through `make`, never invoke `elm-test`, Playwright, or other test runners directly.
- For a focused check, use the matching Make target, such as `make elm_test`, `make e2e_test`, or `make test_openspec`.
- To run the full test suite, use `make all_test` (or its alias `make test_all`).

## Changelog

- The project maintains a `CHANGELOG.md` file at the repository root.
- After completing every task (feature, fix, refactor, etc.), append a short entry to `CHANGELOG.md` describing what was done.
- Use the following format:

```
## [YYYY-MM-DD] <Short title>

- <One-line description of the change>
```

- If `CHANGELOG.md` does not exist yet, create it with a `# Changelog` heading first.
- Keep entries concise — one to three bullet points per task is enough.
- Do not modify previous entries.

## README maintenance

- At the end of every AI task, review `README.md` against the current code, configuration, and documentation.
- Update `README.md` in the same task when a change affects user-visible features, repository structure, prerequisites, `make` targets or npm scripts, environment variables or ports, Firebase configuration, deployment steps, or the license.
- For internal changes that do not affect those areas, leave the README unchanged and explicitly state in the task summary that it was reviewed and did not need an update.
- Keep README descriptions concise and limited to verified current behavior. Keep detailed feature documentation in `docs/`, history in `CHANGELOG.md`, and requirements in `openspec/specs/`. Clearly label unfinished features as planned and link their OpenSpec changes.

## OpenSpec — Grill me

- Before treating a new OpenSpec or a substantive change to an existing artifact in `openspec/changes/` or `openspec/specs/` as ready, run the mandatory “Grill me” review in [`openspec/templates/grill-me.md`](openspec/templates/grill-me.md) and record its outcomes in the change artifacts. This applies to people and AI agents.
- Editorial-only edits (typos, formatting, or comments) that do not affect requirements or behavior are exempt; explicitly confirm that scope when making such an edit.
