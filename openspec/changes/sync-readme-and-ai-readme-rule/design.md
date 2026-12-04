# Design

## Context

See `proposal.md` for motivation and `specs/readme-sync-and-ai-rule/spec.md` for the required README behavior and acceptance scenarios. The repository currently uses `AGENTS.md` for contributor instructions and `CHANGELOG.md` for dated task history. The `Makefile` has a `test_openspec` target but no `docs_check` target.

## Goals / Non-Goals

**Goals:**

- Make the README a concise, accurate entry point and keep future changes aligned with it.
- Preserve the existing Polish documentation convention and link readers to deeper sources.
- Keep validation within existing repository commands and manual link review where no docs checker exists.

**Non-Goals:**

- Add a README translation, CI badge, documentation checker, or new build tooling.
- Update `docs/`, application code, Firebase/Vite configuration, or tests as part of this change.

## Decisions

1. **Use one Polish README.** An English version is deferred; the repository's existing documentation is Polish and an additional translation would add ongoing synchronization work.
2. **Keep the existing coverage badge only.** An extra CI badge is optional and does not materially help the README's entry-point role.
3. **Link planned items to both useful destinations when available.** The README will give a short status description and link to the relevant OpenSpec change; deeper user-facing detail can link to `docs/features/planned-features.md` if that file exists. It will not create dead links to either destination.
4. **Use a soft length target of about 150–200 lines.** Clarity and required sections take priority; move excessive feature detail into `docs/` rather than enforcing a hard line limit.
5. **Validate using existing repository facilities.** Run `make test_openspec`; since `make docs_check` does not exist, manually verify internal README links. Do not add a Make target within this change.
6. **Preserve coordination with `project-documentation-and-features-guide`.** Include its `docs/README.md` entry in the final documentation section, retaining any useful existing contribution from that change.

## Risks / Trade-offs

- **Feature status may be unclear from documentation alone** → Verify behavior in the code and current main specs; omit or mark unverified items as planned.
- **Repository commands or configuration may drift during implementation** → Check the named source files immediately before editing README and verify documented commands and variable names against them.
- **Planned links may target files that do not exist yet** → Link only to confirmed paths and use OpenSpec change links for unfinished work.
