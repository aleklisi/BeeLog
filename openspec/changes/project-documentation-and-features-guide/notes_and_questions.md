# Notatki i pytania — dokumentacja projektu i przewodnik po funkcjach

## Decyzje (potwierdzone)

- **Katalog:** nowy `docs/` z plikami `README.md`, `architecture.md`, `development.md`, `data-model.md`, `deployment.md` oraz `features/`.
- **Pliki funkcji:** `apiaries.md`, `commercial-hives.md`, `mating-apiaries.md`, `queen-rearing.md`, `nfc-and-qr.md`, `settings.md`, `analytics.md`, `planned-features.md`. Nazwy plików po angielsku, `kebab-case`, bez diakrytyków; treść po polsku.
- **Język:** polski, terminologia spójna z `README.md`; nazwy techniczne, komendy, pola i identyfikatory w oryginale.
- **Indeks:** `docs/README.md` linkuje do każdego dokumentu z jednozdaniowym opisem; nowy plik wymaga dopisania do indeksu.
- **Źródła prawdy:** `docs/` = obecne zachowanie; `openspec/specs/` = wymagania; `README.md` = zwięzły przegląd; `CHANGELOG.md` = historia. Bez kopiowania wymagań i wpisów changeloga.
- **Architektura:** opis warstw Elm MVU ↔ porty ↔ `src/firebase.js` ↔ Firestore/Auth/Hosting/analityka oraz co najmniej dwa diagramy Mermaid (warstwy i przepływ danych).
- **Development:** wymagania wstępne, `npm install`, `npm run dev` (port 3000), build, emulatory Firebase, `VITE_FIREBASE_*`, tryb `__E2E__`, wszystkie cele `make` wraz z `docs_check`.
- **Model danych:** kolekcje `pasieczyska`, `hives` + `notes`, `users` + zasoby hodowlane, `breederQueens`, `starterColonies`, `finisherColonies`, `breedingFrames`, `rearingBatches`, `users/{uid}/rearingSequences`; dla każdej przeznaczenie, pola, właściciel, relacje i link do `firestore.rules`.
- **Szablon funkcji:** „Cel”, „Kto i kiedy używa”, „Przepływ użytkownika”, „Kluczowe stany i dane”, „Tryb ciemny i mobile”, „Ograniczenia i przypadki brzegowe”, „Powiązane specyfikacje OpenSpec”. Wszystkie sekcje wymagane, mogą być krótkie.
- **Funkcje planowane:** tylko w `planned-features.md`, wyraźnie oznaczone, z linkiem do zmiany OpenSpec; nigdy jako dostępne.
- **Walidacja linków:** `scripts/check-docs-links.mjs` (tylko Node built-in), skanuje `docs/**/*.md` i `README.md`, sprawdza linki względne, ignoruje `http(s)`, `mailto:`, `tel:`, czyste kotwice i linki w blokach kodu; błąd → kod `1` z plikiem, linią i celem.
- **Make:** nowy cel `docs_check` w `.PHONY`, opisany w `docs/development.md`; **nie** wchodzi początkowo do `test_all`/`all_test`.
- **README:** tylko minimalna sekcja „Dokumentacja” z linkiem do `docs/README.md`; pełna przebudowa należy do zakończonej zmiany `readme-sync-and-ai-rule`.
- **Utrzymanie:** zmiana zachowania/konfiguracji/struktury/komend → aktualizacja `docs/` w tym samym zadaniu; brak wpływu → jawne potwierdzenie.
- **Reguła dla agentów AI:** `AGENTS.md` zawiera sekcję „Documentation maintenance”: agent implementujący funkcję lub zmieniający zachowanie, konfigurację, strukturę, komendę albo model danych aktualizuje `docs/` w tym samym zadaniu, dopisuje nowe dokumenty do indeksu i uruchamia `make docs_check`; przy braku wpływu jawnie potwierdza weryfikację w podsumowaniu.
- **Zakres:** tylko `docs/`, `scripts/check-docs-links.mjs`, `Makefile`, link w `README.md` i sekcja w `AGENTS.md`. Bez kodu Elm/JS, reguł Firestore, konfiguracji Firebase/Vite i testów aplikacji.
- **Testy:** `make test_openspec` + `make docs_check`; bez `elm_test` i `e2e_test`.

## Pytania rozstrzygnięte

- **Czy `docs_check` ma docelowo wejść do `test_all`?** Decyzja odroczona do momentu ustabilizowania dokumentacji. Właściciel: zespół. Wpływ: dodatkowy krok w CI; ryzyko rozjazdu linków. Status: nieblokujące.
- **Czy dokumentacja ma zawierać zrzuty ekranu?** Rekomendacja: nie w pierwszej wersji — szybciej się starzeją i wymagają binariów. Właściciel: zespół. Wpływ: mniejsza liczba rozjazdów, ale mniejsza poglądowość. Status: nieblokujące.
- **Czy `docs/` ma być publikowane poza repozytorium (np. GitHub Pages)?** Poza zakresem; na razie dokumentacja żyje w repo i na GitHubie. Właściciel: zespół. Wpływ: brak wpływu na implementację. Status: nieblokujące.
- **Czy walidować kotwice `#sekcja` w linkach?** Świadomie nie w pierwszej wersji — generowanie slugów dla polskich znaków jest kruche. Właściciel: zespół. Wpływ: literówka w kotwicy nie zostanie wykryta. Status: nieblokujące.
- **Gdzie zapisać regułę dla agentów AI i co ma ją wyzwalać?** Reguła trafia do `spec.md` jako osobne wymaganie oraz do `AGENTS.md` jako sekcja „Documentation maintenance”. Wyzwalaczem jest każda istotna zmiana: zachowanie, konfiguracja, struktura katalogów, komendy i model danych; przy braku wpływu agent jawnie potwierdza weryfikację. Właściciel: zespół. Wpływ: rozszerza zakres zmiany o `AGENTS.md`. Status: rozstrzygnięte.

## Przyjęte rozstrzygnięcia

- `docs_check` pozostaje poza `test_all`/`all_test` do czasu ustabilizowania dokumentacji.
- Pierwsza wersja dokumentacji nie zawiera zrzutów ekranu.
- Dokumentacja pozostaje w repozytorium; nie jest publikowana jako osobna witryna.
- Walidator sprawdza cele plikowe, ale nie kotwice nagłówków.
- Reguła aktualizacji `docs/` przez agenta AI jest osobnym wymaganiem w `spec.md` i sekcją w `AGENTS.md`; obowiązuje przy każdej istotnej zmianie.

## Uwagi implementacyjne

### Kolejność prac

**Etap:** to jest specyfikacja zmiany — katalog `docs/`, skrypt linków i cel `make docs_check` powstają dopiero podczas implementacji.

1. Utworzyć szkielet `docs/` i indeks.
2. Napisać `architecture.md` i `data-model.md` (najwięcej zależy od kodu).
3. Napisać `development.md` i `deployment.md` na podstawie `Makefile`, `package.json`, `firebase.json`, workflowów CI.
4. Napisać dokumenty funkcji na podstawie `openspec/specs/` i kodu.
5. Dodać `planned-features.md` z linkami do zmian OpenSpec.
6. Dodać skrypt linków i cel `make docs_check`.
7. Dodać sekcję „Dokumentacja” w `README.md`.
8. Dodać sekcję „Documentation maintenance” w `AGENTS.md` z regułą aktualizacji `docs/` przez agenta AI.
9. Uruchomić `make docs_check` i `make test_openspec`.

### Skrypt `scripts/check-docs-links.mjs` — algorytm

1. Zbierz pliki: wszystkie `.md` w `docs/` (rekurencyjnie) + `README.md`.
2. Dla każdego pliku czytaj linie; pomijaj zawartość bloków kodu ``` ... ``` oraz inline code.
3. Wyciągaj cele z `[tekst](cel)` i `![alt](cel)`.
4. Pomiń: `http://`, `https://`, `mailto:`, `tel:`, `#...`, pusty cel.
5. Odetnij `#kotwicę` i `?query`, zdekoduj percent-encoding (`decodeURIComponent`).
6. Rozwiąż ścieżkę względem katalogu pliku źródłowego; dla linków zaczynających się od `/` rozwiązuj względem root repo.
7. Sprawdź `fs.existsSync`; dla katalogu wymagaj `README.md` lub `index.md`.
8. Zbierz błędy `{ source, line, target }`, posortuj, wypisz czytelnie, `process.exitCode = 1` przy błędach.
9. Wypisz podsumowanie: liczba plików, linków, błędów.

### Makefile

```make
.PHONY: ... docs_check

docs_check:
	node scripts/check-docs-links.mjs
```

### Zawartość dokumentów

- `architecture.md`: diagram warstw (`flowchart TB`), diagram przepływu (`sequenceDiagram`), opis portów Elm, `frontend/src/index.js`, `src/firebase.js`, PWA, analityka i zgody.
- `development.md`: tabela celów `make`, tabela zmiennych `VITE_FIREBASE_*`, opis emulatorów (`auth` 9099, `firestore` 8080, UI 4000), tryb `__E2E__`.
- `data-model.md`: tabela kolekcji (kolekcja, właściciel, przeznaczenie, relacje), opis podkolekcji `hives/{id}/notes` i `users/{uid}/rearingSequences`.
- `deployment.md`: `make build`, `make deploy`, hosting `dist`, rewrites SPA, CI (build → e2e, coverage, openspec), wymagane sekrety.
- `features/apiaries.md`: lista pasiek, tworzenie, kolejność, przełączanie widoków towarowych/weselnych.
- `features/commercial-hives.md`: struktura ula, korpusy, ramki, matka, krata, historia przeglądów, notatki głosowe.
- `features/mating-apiaries.md`: stany `(B)`, `(M)`, `(N)`, `(UNC)`, terminy +10 dni (1–30), alerty, filtry, drag-and-drop.
- `features/queen-rearing.md`: zasoby, serie `YYYY/NN`, etapy, rezerwacje, priorytety, eksport (jeśli dostępny).
- `features/nfc-and-qr.md`: Web NFC, linki NFC, dynamiczne QR i strona publiczna — z rozróżnieniem stanu obecnego i planowanego.
- `features/settings.md`: sekcje ustawień, i18n, tryb ciemny, usuwanie konta, prywatność/zgody.
- `features/analytics.md`: Firebase Analytics, zdarzenia, zgody, tryb E2E.
- `features/planned-features.md`: udostępnianie pasiek, katalog „Nasze pasieki”, eksport CSV, raporty, izolacja środowisk.

### Koordynacja z `readme-sync-and-ai-rule`

- Ta zmiana dodaje wyłącznie sekcję „Dokumentacja” z linkiem; nie przebudowuje README.
- Zmiana README ma pierwszeństwo przy pełnej reorganizacji; konflikt rozstrzygać na korzyść spójnego, jednego linku do `docs/`.
- Zasada utrzymania dokumentacji jest zdefiniowana tutaj; sekcję o utrzymaniu dokumentacji dopisujemy do `AGENTS.md` w tej zmianie, obok istniejącej sekcji „README maintenance”.

### Pułapki

- Nie linkować do plików spoza repo ani do zasobów sieciowych w `docs_check`.
- Nie używać polskich znaków w nazwach plików — linki i kotwice stają się kruche.
- Nie kopiować pełnych reguł Firestore — opisać model i linkować do `firestore.rules`.
- Nie opisywać funkcji planowanych jako dostępnych; zawsze oznaczać status.
- Przy zmianie nazwy pliku zaktualizować wszystkie linki i indeks, inaczej `docs_check` słusznie zawiedzie.
