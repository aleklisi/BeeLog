# Notatki i pytania — synchronizacja README i reguła aktualizacji przez AI

## Decyzje (potwierdzone)

- **Rola README:** zwięzły przegląd obecnego stanu i punkt wejścia; szczegóły w `docs/`, wymagania w `openspec/specs/`, historia w `CHANGELOG.md`.
- **Język:** polski, terminologia spójna z `docs/` i dotychczasowym README; nazwy techniczne, komendy i identyfikatory w oryginale.
- **Struktura i kolejność:** tytuł + opis, „Przegląd”, „Stos technologiczny”, „Szybki start”, „Konfiguracja środowiska”, „Skrypty i testy”, „Wdrożenie”, „Funkcje”, „Dokumentacja”, „Licencja”.
- **Zwięzłość:** opis funkcji 1–2 zdania lub krótka lista + link do `docs/features/`; bez opisu każdego pola i scenariusza.
- **Zgodność z kodem:** komendy z `Makefile`/`package.json`, zmienne z `src/firebase.js`, port z `vite.config.mjs`, wdrożenie z `firebase.json` i CI.
- **Testy:** wyłącznie cele `make` (`make elm_test`, `make e2e_test`, `make test_openspec`, `make all_test`), bez bezpośrednich wywołań runnerów.
- **Funkcje planowane:** osobna, wyraźnie oznaczona podsekcja z linkiem do zmiany OpenSpec; nigdy jako dostępne.
- **README vs CHANGELOG:** README = stan obecny, CHANGELOG = historia; brak listy „co nowego” i dat w README.
- **README vs docs/OpenSpec:** README linkuje, nie kopiuje; źródłem wymagań jest `openspec/specs/`.
- **Reguła w AGENTS.md:** każde zadanie AI kończy się weryfikacją README; zmiana funkcji/konfiguracji/struktury/komendy/zmiennej/wdrożenia → aktualizacja w tym samym zadaniu; brak wpływu → jawne potwierdzenie sprawdzenia.
- **Lista README-worthy:** nowa/zmieniona funkcja, cel `make`/skrypt `npm`, zmienna środowiskowa/port, krok wdrożenia/konfiguracja Firebase, struktura katalogów, wymagania wstępne, licencja.
- **Brak sekretów:** README nie zawiera kluczy prywatnych, tokenów ani haseł; publiczna konfiguracja Firebase tylko jako nazwy zmiennych.
- **Koordynacja:** `project-documentation-and-features-guide` dodaje tylko link do `docs/`; ta zmiana przebudowuje README i ma pierwszeństwo przy konflikcie.
- **Zakres:** `README.md`, `AGENTS.md`, pliki zmiany OpenSpec; bez kodu aplikacji, reguł Firestore i konfiguracji.
- **Walidacja:** `make test_openspec`; dodatkowo `make docs_check`, jeśli istnieje.

## Pytania otwarte

- **Czy README ma mieć wersję angielską?** Rekomendacja: nie teraz — aplikacja ma i18n, ale dokumentacja repozytorium pozostaje polska. Właściciel: zespół. Wpływ: brak wpływu na implementację. Status: nieblokujące.
- **Czy dodać badge CI obok badge’a pokrycia?** Rekomendacja: opcjonalnie, jeden badge pokrycia wystarcza. Właściciel: zespół. Wpływ: kosmetyczny. Status: nieblokujące.
- **Czy „Planowane funkcje” mają linkować do zmian OpenSpec, czy do `docs/features/planned-features.md`?** Rekomendacja: do obu — krótki opis + link do zmiany, a szczegóły w docs. Właściciel: autor zmiany. Wpływ: nawigacja. Status: nieblokujące.
- **Docelowy limit długości README?** Rekomendacja: około 150–200 linii; powyżej przenosić szczegóły do `docs/`. Właściciel: zespół. Wpływ: czytelność. Status: nieblokujące.

## Uwagi implementacyjne

### Szkic struktury README

**Etap:** to jest specyfikacja zmiany — przebudowa `README.md` i reguła w `AGENTS.md` powstają dopiero podczas implementacji.

1. `# BeeLog (PszczeliGłos / BeeTap)` + jedno zdanie opisu + badge pokrycia.
2. `## Przegląd` — PWA do zarządzania pasieką, praca w terenie, NFC, dyktowanie.
3. `## Stos technologiczny` — Elm MVU, Vite, Tailwind, Firebase (Auth, Firestore, Hosting, Analytics), testy.
4. `## Szybki start` — `npm install`, `npm run dev`, `http://localhost:3000`.
5. `## Konfiguracja środowiska` — tabela `VITE_FIREBASE_*`, emulatory (`auth` 9099, `firestore` 8080, UI 4000), tryb `__E2E__`.
6. `## Skrypty i testy` — tabela celów `make` i skryptów `npm`.
7. `## Wdrożenie` — `make build`, `make deploy`, hosting `dist`, CI.
8. `## Funkcje` — krótkie podsekcje z linkami do `docs/features/*.md`; na końcu `### Planowane funkcje`.
9. `## Dokumentacja` — link do `docs/README.md`, `openspec/specs/`, `CHANGELOG.md`.
10. `## Licencja` — odesłanie do `LICENSE`.

### Szkic reguły do AGENTS.md

```markdown
## README

- Każde zadanie kończy się weryfikacją `README.md`.
- Aktualizuj README, gdy zmienia się funkcja, konfiguracja, struktura, komenda, zmienna środowiskowa lub krok wdrożenia.
- Jeżeli zmiana nie wpływa na README, jawnie napisz w podsumowaniu, że README sprawdzono i aktualizacja nie jest potrzebna.
- README opisuje stan obecny; historia zmian należy do `CHANGELOG.md`.
```

### Weryfikacja przed zakończeniem

- `grep` po README pod kątem komend i porównanie z `Makefile`/`package.json`.
- Sprawdzenie, że każda zmienna `VITE_FIREBASE_*` z README istnieje w `src/firebase.js`.
- Sprawdzenie, że każdy link do `docs/features/` prowadzi do istniejącego pliku (jeśli `docs/` już istnieje).
- Sprawdzenie, że funkcje planowane są oddzielone od dostępnych.
- Uruchomienie `make test_openspec`; jeśli dostępne — `make docs_check`.

### Pułapki

- Nie umieszczać w README wpisów z datami ani listy „co nowego” — to zadanie `CHANGELOG.md`.
- Nie opisywać funkcji planowanych jako dostępnych, nawet jeśli kod częściowo istnieje.
- Nie kopiować szczegółów z `docs/` — README ma tylko linkować.
- Nie dodawać kluczy prywatnych; publiczna konfiguracja Firebase to nazwy zmiennych, nie sekrety.
- Nie zmieniać `Makefile` w tej zmianie; jeśli brakuje `docs_check`, linki weryfikować ręcznie.
- Przy równoległej zmianie `project-documentation-and-features-guide` nie nadpisywać jej linku do `docs/` — upewnić się, że finalna sekcja „Dokumentacja” prowadzi do `docs/README.md`.
