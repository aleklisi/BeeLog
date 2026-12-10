# Proposal: UI i UX wszystkich widoków — seria speców per widok

## Why

BeeLog ma obecnie 12 widoków Elm (plus publiczny katalog i profile w `PublicProfile.elm`) oraz rozproszone style w `frontend/src/styles.css` i inline `style` w widokach. Widoki działają, ale nie mają spójnej analizy UI/UX per ekran, a na ekranach telefonów niektóre formularze, tabele i modale są nieoptymalne (wąskie pola, pequeno cele dotykowe, nakładanie się nagłówków, brak ergonomicznego wykorzystania miejsca na laptopie). Celem tej zmiany jest przygotowanie serii OpenSpeców — jeden na każdy widok — z analizą tego, co można poprawić w UI i UX na danym ekranie, uwzględniając zarówno laptopy/komputery, jak i telefony.

## What Changes

- Jeden otwierający artifact zmiany (niniejszy): decyzje programowe, podejście responsywne, lista widoków i zadania.
- Jeden spec OpenSpec w `openspec/specs/ui-ux-<widok>/` per widok, zawierający: cel, analizę stanu obecnego, możliwości poprawy UI/UX oraz wymagania ze scenariuszami (WHEN/THEN/AND) sprawdzalnymi w teście.
- Każdy spec per widok odnosi się do istniejącego `openspec/specs/ui-responsive-layout/spec.md` zamiast redefiniować globalne zasady responsywności.

## Responsywność: telefon vs laptop — jedna wersja widoku, Tailwind

Style nie są rozbijane na dwie osobne wersje widoków ani dwa osobne arkusze CSS. Zgodnie z `ui-responsive-layout` każdy widok jest pojedynczą implementacją, która dostosowuje się do ekranu za pomocą Tailwind CSS:

- **Telefon (mobile, do ok. 639px):** układ jednokolumnowy, pola formularza na pełną szerokość, nagłówki z zawijaniem przycisków, min. 44px cele dotykowe, tabele/harmonogramy jako karty lub lokalnie przewijane kontenery, modale na pełną szerokość ekranu z wewnętrznym przewijaniem.
- **Laptop / komputer stacjonarny (od 768px):** wielokolumnowe siatki i tabele, pełna szerokość formularzy z ograniczonym marginesem czytania, nagłówki z akcjami obok tytułu, obsługa myszy i klawiatury (skróty strzałkami, drag-and-drop).

Tailwind realizuje to przez modyfikatory `sm:`/`md:`/`lg:` w klasach oraz bestehende media queries w `styles.css` (`@media (max-width: 640px)` i `@media (min-width: 768px)`). Ciemny motyw (`.dark`) pozostaje nienaruszony i działa na obu typach urządzeń.

## Capabilities

### New Capabilities
- `ui-ux-all-views`: Spójna seria speców UI/UX per widok pokrywająca każdy ekran aplikacji, z wymaganiami testowalnymi dla widoku mobilnego i desktopowego.

### Modified Capabilities
- Każdy z istniejących widoków otrzyma swój własny spec UI/UX (patrz lista poniżej).

## Impact

Nowe katalogi w `openspec/specs/ui-ux-*/` oraz `openspec/changes/ui-ux-improvement-all-views/`. Brak zmian w kodzie aplikacji w ramach tej propozycji — specy definiują wymagania do późniejszej implementacji.

## Widoki objęte serią speców (jeden spec na widok)

1. `ui-ux-landing-view` — strona startowa / logowanie (widok publiczny, wylogowany)
2. `ui-ux-apiary-list` — lista pasieczysk (komercyjne i weselne)
3. `ui-ux-commercial-hive-list` — ule w obrębie pasieki towarowej (`PasieczyskoTowarowe`)
4. `ui-ux-hive-detail` — karta ula towarowego (edytor korpusów, notatki, matka, NFC)
5. `ui-ux-mating-apiary-list` — lista ulików weselnych (`Trutowisko`) i sekcja Zapotrzebowanie
6. `ui-ux-mating-hive-detail` — karta uлика weselnego (oś czasu, stany przejść, historia)
7. `ui-ux-queen-rearing` — hodowla matek: partie, szczegóły partii, kalendarz, analiza, komasowanie, Trello
8. `ui-ux-queen-rearing-resources` — zasoby hodowlane (matki hodowlane, ramki hodowlane)
9. `ui-ux-queen-availability` — dzienna dostępność matek linii hodowlanych
10. `ui-ux-performance` — analiza wydajności pasieczysk i serii
11. `ui-ux-todo-view` — widok zadań do zrobienia (pilne zadania i problemy)
12. `ui-ux-settings` — ustawienia i konto (profil publiczny, moduły, zgody, Trello)
13. `ui-ux-public-directory` — publiczny katalog pasiek z mapą
14. `ui-ux-public-profile` — publiczny profil pszczelarza (podgląd i edycja)

## Definition of Done

- Każdy widok z listy powyżej ma własny spec w `openspec/specs/ui-ux-*/spec.md`.
- Każde wymaganie ma co najmniej jeden scenariusz z `WHEN`/`THEN`/`AND`.
- Wszystkie specy przechodzą `openspec validate --all --strict` (`make test_openspec`).
- Każdy spec odnosi się do `ui-responsive-layout` w kwestii telefon vs laptop.
- Decyzje i otwarte pytania zapisane w `notes_and_questions.md`.
- Przeprowadzone review "Grill me" (zobacz `notes_and_questions.md`).
