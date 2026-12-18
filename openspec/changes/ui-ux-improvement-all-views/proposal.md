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

Specy już istniejące (utworzone 2026-12-10, katalog `openspec/specs/ui-ux-*/`):

1. `ui-ux-landing-view` — strona startowa / logowanie (widok publiczny, wylogowany): `Landing`, `Login`
2. `ui-ux-apiary-list` — lista pasieczysk (panel: pasieki, trutowiska, pasieczyska towarowe): widok `ApiaryList` obsługuje trasy `Apiaries`, `MatingApiaries`, `CommercialApiaries`
3. `ui-ux-commercial-hive-list` — ule w obrębie pasieki towarowej (`PasieczyskoTowarowe` / trasa `HiveList`): karty uli, reorder, „Pokaż więcej”
4. `ui-ux-hive-detail` — karta ula towarowego (`HiveDetail`): pasek zakładek (`commercial-hive-detail-tabs`), edytor korpusów, notatki, matka, NFC, panele Varroa i ramka pracy, formularz oceny hodowlanej
5. `ui-ux-mating-apiary-list` — trutowisko / lista ulików weselnych (`Trutowisko`) i sekcja Zapotrzebowanie: zakładki Trutowiska / Zapotrzebowanie
6. `ui-ux-mating-hive-detail` — karta uлика weselnego (`UlikDetail`): oś czasu, stany przejść, historia
7. `ui-ux-queen-rearing` — hodowla matek: partie, szczegóły partii, kalendarz, analiza, komasowanie, Trello (subwidoki `BatchDetail`, `BatchTimeline`, `Calendar`, `Export`, `ResourceAssignment`, `TrelloSection`)
8. `ui-ux-queen-rearing-resources` — zasoby hodowlane (matki hodowlane, ramki hodowlane) + szczegóły zasobu
9. `ui-ux-queen-availability` — dzienna dostępność matek linii hodowlanych
10. `ui-ux-performance` — analiza wydajności pasieczysk i serii
11. `ui-ux-todo-view` — widok zadań do zrobienia (pilne zadania i problemy)
12. `ui-ux-settings` — ustawienia i konto (profil publiczny, moduły, zgody, Trello): zakładki sekcji pasiek i trutowisk
13. `ui-ux-public-directory` — publiczny katalog pasiek z mapą
14. `ui-ux-public-profile` — publiczny profil pszczelarza (podgląd i edycja)

Nowe widoki i powierzchnie UI, które pojawiły się po proposali i wymagają własnych speców:

15. `ui-ux-access` — widoki dostępu (`AccessDenied` „Brak dostępu”, `AccessConfigError` „Błąd konfiguracji dostępu”) — efekt zmiany allowlisty e-mail (`allowed-emails-login-restriction`)
16. `ui-ux-not-found` — strona 404 (`NotFound`)
17. `ui-ux-layout` — powierzchnie wspólne wszystkich widoków: nagłówek `Header`, powiadomienia `Notifications`, wspólne modale `Modals`, baner zgody `ConsentBanner`, polityka prywatności `PrivacyPolicy`

Zaktualizowane widoki (kod zmienił się od proposali — specy do zaktualizowania):
- `ui-ux-hive-detail`: pasek zakładek, panele Varroa/ramka pracy/HiveNotes, formularz oceny hodowlanej
- `ui-ux-settings`: zakładki sekcji pasiek i trutowisk
- `ui-ux-queen-rearing`: subwidoki partii (szczegóły, kalendarz, eksport, zasoby, Trello)
- `ui-ux-mating-apiary-list`: zakładki Trutowiska / Zapotrzebowanie

Każdy nowy spec odnosi się do `openspec/specs/ui-responsive-layout/spec.md` zamiast redefiniować globalne zasady responsywności.

## Definition of Done

- Każdy widok z listy powyżej ma własny spec w `openspec/specs/ui-ux-*/spec.md` (14 już istnieje; 15–17 do przygotowania).
- Zaktualizowane specy (`ui-ux-hive-detail`, `ui-ux-settings`, `ui-ux-queen-rearing`, `ui-ux-mating-apiary-list`) uwzględniają nowe zakładki, panele i subwidoki.
- Każde wymaganie ma co najmniej jeden scenariusz z `WHEN`/`THEN`/`AND`.
- Wszystkie specy przechodzą `openspec validate --all --strict` (`make test_openspec`).
- Każdy spec odnosi się do `ui-responsive-layout` w kwestii telefon vs laptop.
- Decyzje i otwarte pytania zapisane w `notes_and_questions.md`.
- Przeprowadzone review "Grill me" (zobacz `notes_and_questions.md`).
