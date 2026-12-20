# Tasks: Ujednolicenie wyglądu elementów UI

## Etap 1 — Fundament: tokeny i katalog komponentów
- [x] 1.1 Zinwentaryzować wspólne klasy i legacy aliasy; mapowanie ról znajduje się w `Ui.Components` i `styles.css`.
- [x] 1.2 Dodać tokeny i wspólne reguły wymiarów/typografii, zachowując istniejącą paletę.
- [x] 1.3 Rozszerzyć API `Ui.Components` o role, rozmiary, nagłówki sekcji, zakładki, puste stany, badge i elementy tabel/list.
- [x] 1.4 Dodać klasy `.ui-*`, warianty motywu oraz stany interakcji.
- [x] 1.5 Dodać testy Elm dla klas ról/rozmiarów i komponentów.

## Etap 2 — Migracja przycisków i pól formularzy
- [x] 2.1 Zmigrować widoki prywatne do wspólnych ról i klas.
- [x] 2.2 Zmigrować widoki publiczne i wspólne do `Ui.Components`.
- [x] 2.3 Skonsolidować role przycisków; aliasy pozostawić w API/CSS dla istniejących kontraktów.
- [x] 2.4 Zachować fallback `button:not(...)` dla wyjątków domenowych; widoki używają wspólnych klas.

## Etap 3 — Migracja kart, sekcji, nagłówków, zakładek, modali i stanów pustych
- [x] 3.1 Zastąpić powtarzalne karty/podkarty klasami `ui-card`/`ui-subcard`; pozostawić style inline zależne od danych.
- [x] 3.2 Ujednolicić nagłówki i zwijane sekcje.
- [x] 3.3 Ujednolicić paski zakładek do `ui-tabs`/`ui-tab` i atrybutów ARIA.
- [x] 3.4 Ujednolicić modale do wspólnej struktury z semantyką dialogu.
- [x] 3.5 Ujednolicić puste stany, tabele/listy i badge.
- [x] 3.6 Zachować kolory wyjątków domenowych i wspólne wymiary/stany.

## Etap 4 — Testy strażnicze, E2E i weryfikacja wizualna
- [x] 4.1 Dodać E2E guard dla kontraktów UI; widoki importują `Ui.Components`.
- [x] 4.2 Dodać E2E/DOM dla wspólnych klas, ról, motywów, responsywności i reorder.
- [x] 4.3 Zweryfikować responsywne widoki telefonu i desktopu przez E2E; pokrycie obu motywów obejmuje testy ról domenowych.
- [x] 4.4 Uruchomić wymagane testy; wyniki bieżącego uruchomienia są w `notes_and_questions.md`.
- [x] 4.5 Zaktualizować changelog i kolejkę, a README sprawdzić pod kątem wpływu.

## Kryteria akceptacji
- Wszystkie widoki w `frontend/src/Views/**/*.elm` importują `Ui.Components` i nie zawierają zakazanych legacy klas.
- Przyciski, pola, karty, nagłówki, zakładki, modale, puste stany i badge mają wspólne klasy i spójne wymiary/odstępy/stany w obu motywach.
- Paleta i role kolorów oraz wszystkie `data-testid`, etykiety i zachowania są zachowane.
- `make test_all` przechodzi.

## Uzupełnienie konsolidacji interakcji
- [x] 5.1 Ujednolicić reorder kart pasieczysk i uli: przeciąganie całej karty bez osobnego uchwytu; zachować reorder klawiaturą, fokus, usuwanie i otwieranie szczegółów.
- [x] 5.2 Zweryfikować scenariusze przeciągania, sterowania klawiaturą i akcji karty przez `make e2e_test` oraz walidację OpenSpec.
