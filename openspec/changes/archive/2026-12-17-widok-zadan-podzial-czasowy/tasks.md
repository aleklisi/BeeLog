# Tasks

## 1. Logika grupowania czasowego zadań

- [x] 1.1 Dodać funkcję pomocniczą obliczającą datę bieżącą w lokalnej strefie czasowej użytkownika oraz klasyfikującą zadanie do kategorii: Dziś / Jutro / Zaległe / Bez terminu; zweryfikować jednostkowo z `make elm_test`.
- [x] 1.2 Zaimplementować regułę: zadanie z terminem == dziś i niezrobione → Dziś; termin == jutro → Jutro; termin < dziś i niezrobione → Zaległe; brak terminu → Bez terminu; wykonane → brak kategorii.
- [x] 1.3 Zweryfikować granice (przejście północy, zadanie z datą wczorajszą jest zaległe, zadanie z datą jutrzejszą nie jest zaległe) z `make elm_test`.

## 2. Widok zadań z trzema kategoriami i licznikami

- [x] 2.1 Zmodyfikować widok `Todo` tak, aby renderował sekcje „Dziś”, „Jutro”, „Zaległe”, „Bez terminu”, każdą z nagłówkiem i licznikiem zadań w sekcji; zweryfikować z `make elm_test`.
- [x] 2.2 Zadania zaległe renderować z czerwonym wykrzyknikiem i czerwoną etykietą/konturkiem, odróżnialnym w trybie jasnym i ciemnym (`dark:`); zweryfikować z `make elm_test`.
- [x] 2.3 Zachować istniejące grupowanie nasilenia, pasek podsumowania i stany pusty/ładowanie; zweryfikować z `make elm_test` i `make e2e_test`.

## 3. Nawigacja i testy end-to-end

- [x] 3.1 Każda karta zadania w dowolnej kategorii czasowej nawiguje po aktywacji (Enter/Spatą/dotknięcie) do obiektu docelowego (ul, ulik, partia, pasieka); zweryfikować z `make e2e_test`.
- [x] 3.2 Dodać scenariusze E2E dla kategorii Dziś / Jutro / Zaległe / Bez terminu (zadanie pojawia się we właściwej sekcji, licznik się zgadza, kliknięcie nawiguje); zweryfikować z `make e2e_test`.
- [x] 3.3 Uruchomić `make test_openspec` w trybie strict i doprowadzić walidację do stanu zielonego przed wdrożeniem.
