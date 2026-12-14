# Inwentarz wyjściowy i18n (2026-12-13, stan sprzed migracji)

- Pola aliasu `Translations`: 146 (w tym `localize`, `isEnglish`); pola typowane: 144.
- Gałęzie `localizeText` (EN): 348 unikalnych kluczy.
- Pary błędów `translatePolishError`: 24.

## Pola wg właściciela (D4)

- `apiaryList`: 17
- `commercialHives`: 20
- `common`: 32
- `hiveDetail`: 1
- `matingApiary`: 18
- `settings`: 57
- `ulikDetail`: 1

## Literały wg właściciela (D5 wg użycia per plik widoku)

- `apiaryList`: 3
- `commercialHives`: 16
- `common`: 172
- `hiveDetail`: 74
- `matingApiary`: 13
- `modals`: 35
- `settings`: 10
- `ulikDetail`: 25

Pełne listy źródłowe: pola i gałęzie verbatim w `frontend/src/I18n.elm` (HEAD sprzed podziału); korpus równoważności wygenerowano do `frontend/tests/LanguageTest.elm`.
