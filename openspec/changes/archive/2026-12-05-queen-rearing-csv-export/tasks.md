# Tasks

## 1. CSV generator and mapping

- [x] 1.1 Add a pure Elm CSV module with UTF-8 BOM, semicolon separator, RFC 4180 quoting, CRLF, and fixed columns for both exports; verify quoting of semicolons, quotes, CR/LF, Polish characters, and empty values with `make elm_test`.
- [x] 1.2 Map all series columns and localized status labels, leaving absent resource/Trello fields empty; verify fixed column order, local dates, and translations with `make elm_test`.
- [x] 1.3 Map all resource types, including inactive breeder queens, with localized availability and empty type-specific fields; verify representative rows and column order with `make elm_test`.

## 2. Browser downloads and controls

- [x] 2.1 Add client-side Blob download handling through an existing mechanism or a focused port, with the specified filenames from `model.currentDate`; verify local-date filenames and URL cleanup with an E2E download test.
- [x] 2.2 Add two export actions and descriptions to the queen-rearing view, with separate disabled/accessible empty states and no header-only downloads; verify empty and populated cases with `make e2e_test`.
- [x] 2.3 Add PL/EN text, light/dark styling, visible keyboard focus, and minimum touch target sizes using existing button standards; verify rendered states with `make e2e_test`.

## 3. End-to-end verification

- [x] 3.1 Add download tests that parse both CSV files and verify headers plus representative rows, and confirm no download occurs for empty data; verify with `make e2e_test`.
- [x] 3.2 Run `make test_openspec`, `make elm_test`, and `make e2e_test`; verify CSV format, content mapping, translations, and browser downloads pass.
