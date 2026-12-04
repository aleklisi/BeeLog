# Tasks

## 1. Add the reusable review procedure

- [ ] 1.1 Create `openspec/templates/grill-me.md` with the question format, scope checklist, classification rules, decision recording, and definition of done from the spec; verify every required section appears in the template.
- [ ] 1.2 Add the concise mandatory `AGENTS.md` instruction pointing to the template and defining when the procedure applies; verify it distinguishes substantive OpenSpec changes from editorial-only edits.

## 2. Verify workflow guidance

- [ ] 2.1 Review the procedure against the minimum areas in the spec (product behavior, data/security, edge cases, offline/mobile/dark mode, performance/cost, tests); verify any omitted area has a reason in the notes.
- [ ] 2.2 Verify the user-facing guidance requires one question at a time by default and source references for agent-resolvable answers; review the template and AGENTS rule together for consistency.
- [ ] 2.3 Run `make test_openspec` and verify the new template and change artifacts do not introduce validation failures; do not add application tests or a CI gate.
