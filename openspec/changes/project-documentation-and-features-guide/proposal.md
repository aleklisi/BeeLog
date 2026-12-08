# Proposal

## Why
Aplikacja BeeLog (PWA w Elm MVU + Vite + Firebase) rozwija się o kolejne moduły i funkcje: pasieczyska i ule, trutowiska i uliki weselne, hodowlę matek, tagi NFC, dyktowanie głosowe, drag-and-drop, ustawienia, analitykę, a także planowane funkcje, takie jak dynamiczne kody QR, publiczna strona pasieki `/nazwa_pasieki`, katalog „Nasze pasieki”, udostępnianie pasieczysk, eksport CSV czy raporty. Wiedza o tym, jak aplikacja działa, jest dziś rozproszona między `README.md`, `AGENTS.md`, `CHANGELOG.md`, kod Elm/JS, reguły Firestore i specyfikacje OpenSpec.

Brak jednego, aktualnego miejsca z dokumentacją architektury, modelu danych, procesu developmentu i opisu funkcji powoduje, że nowe osoby oraz agenci AI muszą odtwarzać kontekst z kodu, a `README.md` nie może rosnąć w nieskończoność. Potrzebujemy katalogu `docs/` jako źródła wiedzy o **obecnym zachowaniu** systemu, z odesłaniem do OpenSpec jako źródła wymagań.

## What Changes
- Utworzenie katalogu `docs/` z indeksem oraz dokumentami: `architecture.md`, `development.md`, `data-model.md`, `deployment.md` i `features/*.md`.
- Dodanie dokumentacji funkcji z podziałem na moduły: pasieki i ule towarowe, trutowiska i uliki weselne, hodowla matek, NFC/QR, ustawienia i konto, analityka oraz funkcje planowane.
- Uzupełnienie dokumentacji o diagramy Mermaid (architektura i przepływ danych), które GitHub renderuje bez dodatkowych narzędzi.
- Rozdzielenie odpowiedzialności: `docs/` opisuje obecne zachowanie, `openspec/specs/` pozostaje źródłem prawdy dla wymagań, `README.md` daje zwięzły przegląd i linkuje do `docs/`, a `CHANGELOG.md` przechowuje historię zmian.
- Dodanie skryptu `scripts/check-docs-links.mjs` weryfikującego wyłącznie linki wewnętrzne oraz celu `make docs_check`.
- Zdefiniowanie zasady utrzymania dokumentacji: zmiana zachowania, konfiguracji lub struktury wymaga aktualizacji `docs/` w tym samym zadaniu.
- Dopisanie do `AGENTS.md` reguły, że agent AI implementujący funkcję lub inną istotną zmianę aktualizuje `docs/` w tym samym zadaniu i uruchamia `make docs_check`.
- Brak zmian w kodzie aplikacji — zmiana obejmuje wyłącznie dokumentację, skrypt walidacyjny, `Makefile` i `AGENTS.md`.

## Decisions

1. **Lokalizacja i struktura:** dokumentacja trafia do nowego katalogu `docs/`. Struktura jest stała:
   - `docs/README.md` — indeks i nawigacja,
   - `docs/architecture.md` — architektura, moduły, przepływ danych, integracje,
   - `docs/development.md` — środowisko, uruchamianie, konfiguracja, testy, tryb E2E,
   - `docs/data-model.md` — kolekcje Firestore, właścicielstwo, relacje, reguły,
   - `docs/deployment.md` — build, hosting, Firebase, CI,
   - `docs/features/` — dokumenty funkcji.
2. **Pliki funkcji:** `docs/features/apiaries.md`, `commercial-hives.md`, `mating-apiaries.md`, `queen-rearing.md`, `nfc-and-qr.md`, `settings.md`, `analytics.md`, `planned-features.md`. Nazwy plików w `kebab-case`, po angielsku i bez znaków diakrytycznych (stabilne linki); treść po polsku.
3. **Język i styl:** cała treść po polsku, spójna terminologicznie z `README.md` (np. „pasieczysko”, „ulik weselny”, „trutowisko”, „korpus”, „półnadstawka”, „kraty odgrodowe”). Nazwy techniczne, komendy, pola i identyfikatory pozostają w oryginalnym brzmieniu.
4. **Źródło prawdy:** `openspec/specs/` definiuje wymagania; `docs/` opisuje, jak system działa obecnie; `README.md` to zwięzły przegląd; `CHANGELOG.md` to historia. Dokumentacja nie kopiuje treści wymagań ze specyfikacji, tylko linkuje do właściwego pliku w `openspec/specs/<domena>/spec.md`.
5. **Indeks:** `docs/README.md` zawiera krótki opis projektu, listę wszystkich dokumentów z jednozdaniowym opisem oraz sekcję „Jak czytać tę dokumentację” (od ogółu do szczegółu). Każdy nowy plik w `docs/` musi być dodany do indeksu.
6. **Architektura:** `docs/architecture.md` opisuje podział na warstwy (Elm MVU, porty w `frontend/src/index.js`, `src/firebase.js`, Cloud Firestore, Firebase Auth, Hosting, analityka, PWA), strukturę katalogów, przepływ zdarzeń Elm ↔ JS ↔ Firebase oraz diagram Mermaid przepływu danych. Diagramy Mermaid są wymagane co najmniej dwa: architektura warstw i przepływ danych użytkownika.
7. **Development:** `docs/development.md` opisuje wymagania wstępne (Node 24 w CI, Elm 0.19.1), `npm install`, `npm run dev` (port 3000), build, emulatory Firebase, zmienne `VITE_FIREBASE_*`, tryb `__E2E__`, oraz wszystkie cele `make` (`elm_test`, `e2e_test`, `rules_test`, `test_openspec`, `test_all`/`all_test`, `build`, `deploy`, `docs_check`). Komendy muszą być zgodne z `Makefile` i `package.json`.
8. **Model danych:** `docs/data-model.md` opisuje kolekcje `pasieczyska`, `hives` (z podkolekcją `notes`), `users` (z podkolekcjami zasobów hodowlanych), `breederQueens`, `starterColonies`, `finisherColonies`, `breedingFrames`, `rearingBatches` oraz `users/{uid}/rearingSequences`. Dla każdej kolekcji: przeznaczenie, najważniejsze pola, klucz właściciela (`adminId` lub `userId`), relacje i odesłanie do `firestore.rules`. Dokument nie powiela pełnej treści reguł — wskazuje plik i opisuje model uprawnień.
9. **Dokumenty funkcji:** każdy plik w `docs/features/` ma stałe sekcje: „Cel”, „Kto i kiedy używa”, „Przepływ użytkownika”, „Kluczowe stany i dane”, „Tryb ciemny i mobile”, „Ograniczenia i przypadki brzegowe”, „Powiązane specyfikacje OpenSpec”. Sekcje mogą być krótkie, ale nie mogą być pominięte.
10. **Funkcje planowane:** `docs/features/planned-features.md` opisuje wyłącznie funkcje jeszcze niezaimplementowane, wyraźnie oznaczone jako planowane, z linkiem do odpowiedniej zmiany OpenSpec. Dokumentacja nie może przedstawiać funkcji planowanych jako dostępnych.
11. **Link z README:** `README.md` otrzymuje sekcję „Dokumentacja” z linkiem do `docs/README.md` oraz kilkoma najważniejszymi linkami bezpośrednimi. Pełna reorganizacja README należy do zakończonej zmiany `readme-sync-and-ai-rule`; ta zmiana dodaje tylko link, aby uniknąć konfliktu.
12. **Walidacja linków:** nowy skrypt `scripts/check-docs-links.mjs` korzysta wyłącznie z modułów wbudowanych Node (`node:fs`, `node:path`, `node:url`), bez nowych zależności. Skanuje pliki `.md` w `docs/` oraz `README.md`, sprawdza linki względne do plików, ignoruje linki zewnętrzne `http(s)`, `mailto:`, `tel:`, czyste kotwice `#...` oraz linki w blokach kodu. Nie waliduje istnienia sekcji docelowych (kotwic `#...`) — to świadome ograniczenie.
13. **Make:** cel `docs_check` uruchamia `node scripts/check-docs-links.mjs`, jest dodany do `.PHONY` i opisany w `docs/development.md`. Cel **nie** jest początkowo częścią `test_all`/`all_test`; można go dodać później, gdy dokumentacja się ustabilizuje.
14. **Utrzymanie:** po każdej zmianie zachowania, konfiguracji, struktury katalogów lub komend należy zaktualizować odpowiedni dokument w `docs/` w tym samym zadaniu. Jeśli zmiana nie wpływa na dokumentację, autor jawnie to potwierdza. Zasada dla agentów AI zostanie dopisana do `AGENTS.md` w ramach tej zmiany jako sekcja „Documentation maintenance”, spójna z istniejącą sekcją „README maintenance”.
15. **Zakres:** wyłącznie `docs/`, `scripts/check-docs-links.mjs`, `Makefile` (cel `docs_check`), minimalny link w `README.md` i sekcja o utrzymaniu dokumentacji w `AGENTS.md`. Bez zmian w kodzie Elm, regułach Firestore, konfiguracji Firebase/Vite i testach aplikacji.
16. **Testy:** `make test_openspec` oraz `make docs_check`. Nie uruchamiamy `make elm_test` ani `make e2e_test`, ponieważ zmiana nie dotyka kodu aplikacji.
17. **Reguła dla agentów AI:** agent implementujący funkcję lub zmieniający zachowanie, konfigurację, strukturę, komendę albo model danych aktualizuje właściwy dokument w `docs/` w tym samym zadaniu, dopisuje nowy dokument do indeksu i uruchamia `make docs_check`. Przy zmianie bez wpływu na dokumentację agent jawnie potwierdza jej weryfikację w podsumowaniu zadania. Reguła trafia do `AGENTS.md` i jest weryfikowana scenariuszami w `spec.md`.

## Capabilities

### New Capabilities

- `project-documentation-and-features-guide`: Repository documentation that describes current behavior and supports link validation.

### Modified Capabilities

None.

## Impact
- Affected specs: `project-documentation-and-features-guide`
- Affected code: nowy katalog `docs/` (indeks, architektura, development, model danych, deployment, dokumenty funkcji), `scripts/check-docs-links.mjs`, `Makefile` (cel `docs_check`), sekcja „Dokumentacja” w `README.md`, sekcja o utrzymaniu dokumentacji w `AGENTS.md`.
- Poza zakresem: kod Elm i JS, `firestore.rules`, `firebase.json`, `vite.config.mjs`, testy `make elm_test` i `make e2e_test`, pełna przebudowa README (należy do `readme-sync-and-ai-rule`), wpis w `CHANGELOG.md` (dodawany przy implementacji zgodnie z regułą repozytorium).

## Pytania i odpowiedzi

- **Czy `docs_check` ma docelowo wejść do `test_all`?** Decyzja odroczona do momentu ustabilizowania dokumentacji. Właściciel: zespół. Wpływ: dodatkowy krok w CI; ryzyko rozjazdu linków. Status: nieblokujące.
- **Czy dokumentacja ma zawierać zrzuty ekranu?** Rekomendacja: nie w pierwszej wersji — szybciej się starzeją i wymagają binariów. Właściciel: zespół. Wpływ: mniejsza liczba rozjazdów, ale mniejsza poglądowość. Status: nieblokujące.
- **Czy `docs/` ma być publikowane poza repozytorium (np. GitHub Pages)?** Poza zakresem; na razie dokumentacja żyje w repo i na GitHubie. Właściciel: zespół. Wpływ: brak wpływu na implementację. Status: nieblokujące.
- **Czy walidować kotwice `#sekcja` w linkach?** Świadomie nie w pierwszej wersji — generowanie slugów dla polskich znaków jest kruche. Właściciel: zespół. Wpływ: literówka w kotwicy nie zostanie wykryta. Status: nieblokujące.

## Przyjęte rozstrzygnięcia

- `docs_check` pozostaje poza `test_all`/`all_test` do czasu ustabilizowania dokumentacji.
- Pierwsza wersja dokumentacji nie zawiera zrzutów ekranu.
- Dokumentacja pozostaje w repozytorium; nie jest publikowana jako osobna witryna.
- Walidator sprawdza cele plikowe, ale nie kotwice nagłówków.
- Reguła aktualizacji `docs/` przez agenta AI trafia do `AGENTS.md` w tej zmianie; wyzwalaczem jest każda istotna zmiana (zachowanie, konfiguracja, struktura, komendy, model danych), a przy braku wpływu agent jawnie potwierdza weryfikację dokumentacji.
