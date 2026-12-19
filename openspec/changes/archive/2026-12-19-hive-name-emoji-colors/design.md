# Design

## Context

See proposal.md for motivation. Current state:
- Hive names are stored as plain strings in the `Hive.name` field (Types.Hive)
- New hive creation uses `Hive.NewHiveValidation.validateNewHive` which only checks for non-empty name
- Hive rename uses `UpdateRenameHiveInput` and `SubmitRenameHive` with no validation beyond empty check
- Ulik (mating hive) names follow the same pattern via `newUlikName` / `UpdateNewUlikName`
- Hive snapshots include `hive.name` directly in `Hive.Snapshot.hiveSnapshotText`
- Ulik snapshots include `ulik.name` directly in `Hive.Snapshot.ulikSnapshotText`
- No Firestore schema changes needed — names remain strings

## Goals / Non-Goals

**Goals:**
- Allow users to paste/type the 6 colored circle emojis (🔴🟠🟡🟢🔵🟣) anywhere in hive and ulik names
- No validation blocking these emojis; they pass through to Firestore unchanged
- Names with emojis render correctly in all views (apiary list, hive detail, modals, snapshots)
- Zero backend/model/schema changes

**Non-Goals:**
- Emoji picker UI (users copy/paste from OS picker)
- Validation/sanitization beyond allowing the 6 specific emojis
- Support for arbitrary emojis beyond the 6 circles
- Changes to queen marking color emojis (already covered by `kolory-opalitkow-emotikony` spec)

## Decisions

### 1. No additional validation on the name field

**Decision:** Keep existing validation (non-empty only). The 6 circle emojis are valid Unicode characters and require no special handling in Elm strings.

**Rationale:**
- Elm `String` type handles Unicode natively
- Firestore stores strings as-is
- Adding allowlist validation would be premature; users can already paste any Unicode
- If abuse becomes a problem, a future change can add sanitization

**Alternatives considered:**
- Allowlist validation (reject names with other emojis) — adds complexity, not requested
- Emoji picker component — out of scope, users can use OS emoji picker

### 2. No changes to `Hive.NewHiveValidation`

**Decision:** The current `validateNewHive` only checks `String.isEmpty (String.trim input.name)`. This already allows any Unicode including the target emojis.

**Rationale:** Zero code change needed for creation flow.

### 3. No changes to rename flow

**Decision:** `UpdateRenameHiveInput` directly assigns the string to `renameHiveInput`; `SubmitRenameHive` sends it to `jsUpdateHiveName`. No validation occurs.

**Rationale:** Consistent with creation flow.

### 4. Ulik names follow same approach

**Decision:** Apply identical handling to ulik (mating hive) names via `newUlikName` / `UpdateNewUlikName`.

**Rationale:** Same user need, same technical implementation.

### 5. Snapshot text requires no changes

**Decision:** `hiveSnapshotText` and `ulikSnapshotText` concatenate `hive.name` / `ulik.name` directly. Emojis render automatically.

**Rationale:** String interpolation in Elm preserves Unicode.

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Users paste other emojis or problematic Unicode | Acceptable for MVP; can add sanitization later if needed |
| Emoji rendering varies by OS/font | Native Unicode emojis render on all modern platforms |
| Very long names with many emojis break layout | Existing CSS handles overflow; no change needed |
| Screen readers announce emoji names | Standard behavior; emojis have descriptive names |

## Migration Plan

1. No database migration needed — existing names unchanged
2. No Firestore rules/index changes
3. Deploy frontend changes only
4. Rollback: revert frontend commit

## Open Questions

None — implementation is straightforward with no external dependencies.