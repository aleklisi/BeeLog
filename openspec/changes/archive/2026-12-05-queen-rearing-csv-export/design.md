# Design

## Context

See `proposal.md` and the delta spec. Queen-rearing data already exists in Elm models and translations; downloads can be generated in the browser without introducing a server endpoint.

## Goals / Non-Goals

**Goals:** export series and breeding resources as localized, spreadsheet-friendly files and keep generation independently testable.

**Non-Goals:** ZIP bundles, server-side export, changing Firestore data, or exporting only the currently filtered subset.

## Decisions

- **Build CSV with a pure Elm module.** Pass typed series/resources and translations and return a string; keep browser download handling at the existing JS/port boundary. Reuse an existing download mechanism if available.
- **Use the recorded semicolon dialect.** UTF-8 BOM, semicolon separator, RFC 4180 quoting, CRLF, fixed column order, localized headers/statuses, and empty strings for absent data support Polish spreadsheet defaults and predictable parsing.
- **Export the complete current collection for each action.** Include inactive breeder queens for archival use; include all series regardless of current search/status filters. Keep series and resources as separate downloads.
- **Use local model date for filenames.** Derive `YYYY-MM-DD` from `model.currentDate`, avoiding UTC rollover; ensure the model date is initialized before enabling export.
- **Disable each action when its dataset is empty.** Explain why and do not download a header-only file.
- **Reuse shared UI and translation patterns.** Maintain keyboard, touch, light/dark, and PL/EN behavior; do not introduce new semantic colors or dependencies.

## Risks / Trade-offs

- **CSV dialect differs from comma-separated tools** → Document the semicolon format and test quoting with a parser that honors quoted delimiters.
- **Large exports can use browser memory** → Keep exports client-side for expected app-sized collections; a streaming/server design is a separate follow-up if real volume requires it.
- **Translation/mapping omissions can corrupt columns** → Keep column definitions centralized and test fixed order and localized labels for both languages.
