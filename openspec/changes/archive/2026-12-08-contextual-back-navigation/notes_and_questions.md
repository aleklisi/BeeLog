# Notes and questions

## Decyzje (potwierdzone)

1. **Wszystkie widoki po zalogowaniu trafiają do historii** — każde przejście menu, drill-down, Todo → cel, Settings i Performance jest zapisywane. Powrót prowadzi do faktycznie poprzedniego widoku. Potwierdzone przez użytkownika 2026-12-07.
2. **Przekierowania po akcjach zastępują bieżący wpis** — przeniesienie ulika oraz usunięcie serii lub zasobu hodowlanego nie odkłada szczegółów do historii, więc powrót nie otwiera nieaktualnego widoku. Potwierdzone przez użytkownika 2026-12-07.
3. **Rozmieszczenie przycisków powrotu bez zmian** — zmienia się wyłącznie cel. Nie dodajemy przycisków na listach głównych. Potwierdzone przez użytkownika 2026-12-07.
4. **Tylko przyciski w aplikacji** — historia przeglądarki i adresy URL pozostają poza zakresem. Potwierdzone przez użytkownika 2026-12-07.

## Fakty AI-resolvable

- Obecne przyciski powrotu i ich cele: `Views/UlikDetail.elm:152`, `Views/HiveDetail.elm:36`, `Views/Trutowisko.elm:128`, `Views/PasieczyskoTowarowe.elm:36`, `Views/Todo.elm:49`, `Views/Settings.elm:178`, `Views/Performance.elm:88`, `Views/QueenRearing.elm:1173`, `Views/QueenRearingResources.elm:339,463`.
- `todoReturnView` jest ustawiane wyłącznie w gałęzi `NavigateTo` w `Main.elm:2549-2574` i tylko dla celów szczegółowych, dlatego powrót z projekcji otwartej z Todo prowadzi do `ApiariesView`.
- `performanceReturnView` jest ustawiane w `OpenPerformance` (`Main.elm:2688`) i używane tylko przez widok Performance.
- `previousPrimaryView` (`Main.elm:1235,1260,1295,1320,1344,1379`) służy do wyboru widoku po wyłączeniu modułu w Settings; nie jest celem przycisku powrotu.
- Deep linki `#hive/...`, `#ulik/...`, `#apiary/...` i `#breeding-frame/...` są obsługiwane w `init` oraz `HashChanged` (`Main.elm:80-133,1700-1760,3038-3101`). Przy świeżym wejściu historia jest pusta, więc wymagany jest fallback kontekstowy.
- Encje `ViewState` przenoszą pełny kontekst (apiaryId, hiveId/ulikId, batchId), więc wpisy historii nie wymagają dodatkowego modelu danych.
- Firestore nie przechowuje stanu nawigacji; zmiana jest wyłącznie po stronie Elm.

## Pytania otwarte

Brak pytań blokujących.

## Obszary grill-me

- **Zachowanie produktu i przepływ użytkownika**: historia LIFO dla wszystkich widoków po zalogowaniu, powrót bez dokładania wpisu, fallbacki dla NFC.
- **Model danych / Firestore**: brak zmian w Firestore; `viewHistory` jest ulotne i istnieje tylko w `Model`.
- **Uprawnienia i bezpieczeństwo**: brak zmian; historia czyści się przy logowaniu/wylogowaniu i wyłączeniu modułu.
- **Przypadki brzegowe i błędy**: pusta historia, duplikat bieżącego widoku, przekierowania po przeniesieniu/usunięciu, widoki publiczne i login poza historią.
- **Offline / PWA / mobile / dark mode**: brak zmian w komponentach przycisków; zachowanie dotykowe i kolory pozostają takie same.
- **Wydajność i koszt**: brak dodatkowych odczytów/zapisów; historia ograniczona do 20 elementów w pamięci.
- **Testy i kryteria akceptacji**: testy jednostkowe Elm dla stosu oraz testy E2E dla powrotu z projekcji, Settings i Performance.
