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

## Firebase environments

The app supports two Firebase projects:
- **dev** (`beelog-4ec14`, default): `VITE_FIREBASE_ENV=dev` — testowanie i wdrożenia dev.
- **prod** (`bee-log-prod`): `VITE_FIREBASE_ENV=prod` — wersja produktowa, wdrażana automatycznie po merge do `main`.

`src/firebase.js` wybiera konfigurację ze zmiennych `VITE_FIREBASE_*` (bez sufiksu dla dev, z sufiksem `_PROD` dla prod). Jeśli `VITE_FIREBASE_ENV=prod`, używa `VITE_FIREBASE_PROJECT_ID_PROD` (`bee-log-prod`) i pozostałych zmiennych z sufiksem `_PROD`.

## Build & deploy targets

- `make build-dev` / `make deploy-dev` — buduje i wdraża na `beelog-4ec14` (dev).
- `make build-prod` / `make deploy-prod` — buduje z `VITE_FIREBASE_ENV=prod` i wdraża na `bee-log-prod`.
- `make test_all` uruchamia `elm_test`, `e2e_test`, `test_openspec` przed każdym deployem.

## Agentic OpenSpec workflow (dev → prod)

Gdy agent podejmuje zmiany z OpenSpec:

1. **Implementuje** zmiany we własnej gałęzi `feature/<agent>-T<id>-<tytul>`.
2. **Commit**uje zmiany i pcha gałąź na GitHuba.
3. **Tworzy Pull Request** do `main` (testy `make test_all` muszą przejść przed PR).
4. Po **zacommitowaniu** i **otwarciu PR**, zmiany są gotowe do przetestowania na **dev** (`make deploy-dev` lub ręczny deploy na `beelog-4ec14`).
5. Po **przetestowaniu** i **zacommitowaniu** zmiany na `main` (merge PR), workflow `deploy-prod.yml` uruchamia się automatycznie: `make test_all` → `build-prod` → `firebase deploy --project bee-log-prod`.
6. Kod z prod jest na branchu `main`.

PR nie może być scalany bez zielonego CI (`ci.yml`) — deploy na prod następuje dopiero po zielnym pipeline i merge do `main`.

## OpenSpec — spec implementation queue (mandatory)

- `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` at the repository root is the living queue of specs/changes still to implement, with their dependencies and recommended implementation order. It is not a one-off analysis: keep it current.
- Agents (and humans) **must update that queue in the same task** whenever any of the following happens:
  - a new OpenSpec change or spec is added under `openspec/changes/` or `openspec/specs/`;
  - an existing spec/change is substantively changed (scope, requirements, dependencies, status, or superseded/replaced by another spec);
  - a spec is implemented, wholly or partly, or archived (e.g. via `openspec archive`);
  - a decision changes the order or unblocks/blocks a spec (e.g. choosing between competing specs, or a new library/dependency that enables or blocks another spec).
- The update must cover every affected place in the queue file: the overview table of active changes, the dependencies section, the recommended implementation order/phases (renumber the phases/steps if needed), the critical path, and any “blocks / blocked by” notes. Leave no part of the file contradicting the new state.
- After implementing a spec, remove it from the “to implement” queue or mark it done/archived as appropriate; never leave an implemented spec queued as if it were still pending. For a partly implemented spec, state what remains and its new status.
- Editorial-only edits (typos, formatting, or comments) that do not change scope, status, dependencies, or order are exempt; explicitly confirm that scope when making such an edit.
- Never declare a task that adds, changes, or implements a spec complete before the queue update is done (or the editorial-only exemption above is stated). Mention the queue update in the task summary.
- Note: the queue file is currently listed in `.gitignore`, so updating it is a local-worktree change that is not committed/shared between worktrees. Update it in place and flag this in the task summary; do not silently force-add it unless the repository owner asks for that.
