# Notes and questions

## Decyzje (potwierdzone)

1. **Zapis powiązania zamiast notatki** — target dostaje wpis `combinedFrom`, źródło `combinedInto`. W widoku szczegółów numer serii jest klikalnym linkiem prowadzącym do drugiej serii. Pole notatki pozostaje wyłącznie dla użytkownika i nie jest modyfikowane przez komasowanie. Potwierdzone przez użytkownika 2026-12-07.
2. **Suma przyjętych mateczników** — nowa wartość trafia do `acceptedCount` jako suma dotychczasowego `acceptedCount` targetu i liczby wpisanej w formularzu dla serii źródłowej. `graftCount` pozostaje bez zmian, chyba że suma jest większa — wtedy jest podnoszony do sumy. Potwierdzone przez użytkownika 2026-12-07.

## Fakty AI-resolvable

- Przycisk „Skomasuj” jest renderowany w sekcji przejść statusu **W_STARTERZE**, obok „Przenieś do finishera” (`frontend/src/Views/QueenRearing.elm`).
- Seria źródłowa musi być w **W_STARTERZE**, a target w **W_STARTERZE** lub **W_FINISHERZE** — wynika to z `validateCombine` w `frontend/src/QueenRearing/Domain.elm` oraz `index.js`.
- Tylko seria w finisherze ma zwykle zapisany `acceptedCount`; seria w starterze ma `acceptedCount = Nothing` do momentu przejścia do finishera (`index.js`, obsługa `toFinisher`). Dlatego formularz pyta o liczbę przyjętych mateczników serii źródłowej, a target dokłada swoją zapisaną wartość.
- Pola `combinedFrom` / `combinedInto` już istnieją w modelu i są kodowane/dekodowane z wartościami domyślnymi (`frontend/src/Types/QueenRearing.elm`).

## Pytania otwarte

Brak pytań blokujących.

## Obszary grill-me

- **Zachowanie produktu i przepływ użytkownika**: przycisk przeniesiony obok „Przenieś do finishera”; formularz pyta o przyjęte mateczniki; linki w szczegółach prowadzą do drugiej serii.
- **Model danych / Firestore**: wykorzystano istniejące pola `combinedFrom` i `combinedInto`; transakcja aktualizuje oba dokumenty.
- **Uprawnienia i bezpieczeństwo**: brak zmian w regułach Firestore; nowe pola zapisuje ta sama ścieżka co dotychczasowe aktualizacje serii.
- **Przypadki brzegowe i błędy**: walidacja liczby `0..source.graftCount`, wymagana ramka hodowlana targetu, brak targetu lub self-combine odrzucane przez `validateCombine`.
- **Offline / PWA / mobile / dark mode**: UI korzysta z istniejących stylów i komponentów (`Ui.actionButton`, `Ui.modalView`, kolory dark mode przez `inputBg`/`inputColor`).
- **Wydajność i koszt**: jedna transakcja i jeden dodatkowy odczyt obu dokumentów; brak nowych kolekcji.
- **Testy i kryteria akceptacji**: zaktualizowane testy Elm (`calculateCombinedAcceptedCount`, `validAcceptedCount`) oraz E2E (suma 10 + 8 = 18, klikalne linki w obie strony).
