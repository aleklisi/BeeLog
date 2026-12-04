# Design

## Context

See `proposal.md` and the delta spec for the review procedure. The repo uses `AGENTS.md` for contributor guidance and OpenSpec artifacts for change requirements; no existing CLI hook verifies a discussion took place.

## Goals / Non-Goals

**Goals:** make requirements discovery repeatable, visible in artifacts, and usable without special tooling.

**Non-Goals:** modify the OpenSpec CLI, add CI enforcement, or create a dated transcript for every short review.

## Decisions

- **Use an instruction plus a reusable Markdown template.** `AGENTS.md` points to `openspec/templates/grill-me.md`; agents can follow the same procedure with any supported OpenSpec CLI.
- **Keep enforcement human/process based in this change.** `make test_openspec` validates artifacts but does not detect whether questions were asked. A CI blocker would require new machine-readable state and is deferred.
- **Permit manual template use; do not extend CLI generation.** This avoids coupling the process to a tool implementation outside this repository.
- **Record resolved decisions in proposal, spec, and notes.** Add a dated session log only for long sessions or many decisions; do not add routine timestamps to concise changes.
- **Ask decision questions one at a time by default.** Batch only when the user explicitly requests it; classify code/spec facts as agent-resolvable with cited sources.

## Risks / Trade-offs

- **Manual guidance can be skipped** → Make its required completion evidence explicit and include it in the definition of done.
- **Review overhead can grow** → Scale question depth to change size and exclude editorial-only edits as defined by the spec.
