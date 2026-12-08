# Tasks

## 1. Create the documentation structure

- [ ] 1.1 Add `docs/README.md`, architecture, development, data-model, and deployment documents in Polish, including the two Mermaid diagrams; verify every document is indexed and diagrams render as valid Mermaid.
- [ ] 1.2 Add the specified implemented-feature pages and planned-features page using the required section template; verify each behavior against code and each planned item links to its OpenSpec change.
- [ ] 1.3 Document commands, environment variables, collections, ownership, relations, deployment, and tests from their source files; verify every command and model reference against the repository.
- [ ] 1.4 Add the “Documentation maintenance” section to `AGENTS.md` requiring AI agents to update `docs/` for behavior, configuration, structure, command, or data-model changes, run `make docs_check`, and explicitly confirm when no docs update is needed; verify it lives beside “README maintenance” without duplicating it.

## 2. Add documentation link validation

- [ ] 2.1 Implement `scripts/check-docs-links.mjs` using Node built-ins to check README and docs Markdown links while skipping external schemes, anchors, and code blocks; verify valid links pass and missing targets report source, line, and target.
- [ ] 2.2 Add the `.PHONY` `docs_check` target without adding it to `test_all`/`all_test`; verify `make docs_check` succeeds on the completed docs and default test target composition is unchanged.
- [ ] 2.3 Add the minimal README documentation link while preserving the full README restructure owned by `readme-sync-and-ai-rule`; verify no overlapping sections are rewritten.

## 3. Complete and verify

- [ ] 3.1 Run `make docs_check` and `make test_openspec`; verify all local links pass and no documentation specs fail strict validation.
