# Design

## Context

See `proposal.md` and the delta spec. Current behavior is discoverable in Elm/JavaScript, Firebase configuration, CI, and existing OpenSpec specs; documentation needs to describe behavior without becoming a second requirements source.

## Goals / Non-Goals

**Goals:** create navigable, source-checked documentation for current behavior and a lightweight local-link checker.

**Non-Goals:** publish a separate docs site, add screenshots, enforce documentation checks in the default `all_test` suite initially, or duplicate OpenSpec requirements.

## Decisions

- **Keep Markdown under `docs/` and index every document.** Use Polish prose and stable English kebab-case filenames; Mermaid diagrams communicate architecture without binary images.
- **Separate current behavior from planned work.** Feature pages describe implemented behavior; planned features appear only in the dedicated planned-features page with OpenSpec links.
- **Use current code/configuration as documentation evidence.** Verify commands against `Makefile`/`package.json`, data against models/rules, and deployment against Firebase/CI files.
- **Implement link checking with Node built-ins.** Check local file targets in README/docs, skip code spans/blocks and external schemes, and do not validate anchors in the first version because Polish heading slug behavior varies.
- **Keep `docs_check` opt-in initially.** Do not add it to `test_all`/`all_test` until the docs tree stabilizes; validate it directly during this change.
- **Keep docs in the repository.** No GitHub Pages or external publication step is needed.
- **Coordinate the README entry with `readme-sync-and-ai-rule`.** This change adds the minimal docs link only; the completed README synchronization change owns the full restructure.
- **Make the maintenance rule binding for AI agents.** Add a dedicated requirement and an `AGENTS.md` section so agents implementing features update `docs/` in the same task, run `make docs_check`, and explicitly confirm when no docs change is needed.

## Risks / Trade-offs

- **Documentation can drift from implementation** → Require same-task docs updates and verify every factual claim against its source file.
- **Agents may skip documentation updates** → Encode a dedicated requirement and an `AGENTS.md` rule with explicit confirmation and `make docs_check`.
- **Link checker can miss broken anchors or unusual Markdown syntax** → State its limits and test representative relative/root-relative links; anchor checking remains out of scope.
- **README changes may overlap** → Keep this change to a minimal documentation entry and preserve the full structure owned by the other change.
