# Proposal

## Why

`README.md` is an entry point for new contributors and AI agents, but can drift from the application's current behavior, commands, and configuration. This change brings it up to date and establishes a durable rule for agents to check and maintain it as part of future work.

## What Changes

- Rewrite `README.md` in Polish as a concise guide to the current project, with sections for overview, technology, quick start, environment setup, scripts and tests, deployment, features, documentation, and license.
- Verify documented commands, environment variables, features, and deployment steps against repository sources.
- Add an `AGENTS.md` rule requiring README review for every AI task, same-task updates for README-relevant changes, and an explicit completion note when no update is needed.
- Keep current features separate from planned features; link planned items to their OpenSpec changes and supporting documentation where available.
- Keep README focused on current state; use `docs/` for detail, `CHANGELOG.md` for history, and `openspec/specs/` for requirements.
- Limit implementation changes to `README.md`, `AGENTS.md`, and this change's OpenSpec artifacts.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `readme-sync-and-ai-rule`: Define README content, maintenance, and verification behavior.

## Impact

- Files: `README.md`, `AGENTS.md`, and this change's OpenSpec artifacts.
- Sources of truth to check while updating README: `Makefile`, `package.json`, `vite.config.mjs`, `src/firebase.js`, `firebase.json`, CI workflows, and `openspec/specs/`.
- No application code, Firebase/Vite configuration, security rules, or application tests are in scope.

## Pytania i odpowiedzi

- **Wersja angielska:** nie dodajemy jej w tej zmianie; README i dokumentacja repozytorium pozostają po polsku.
- **Badge CI:** nie dodajemy kolejnego badge'a; pozostaje istniejący badge pokrycia.
- **Linki planowanych funkcji:** krótki opis będzie linkował do odpowiedniej zmiany OpenSpec, a do `docs/features/planned-features.md` tylko wtedy, gdy taki plik istnieje i zawiera szczegóły.
- **Długość README:** około 150–200 linii to cel, nie twardy limit; szczegóły ponad tę potrzebę trafiają do `docs/`.
