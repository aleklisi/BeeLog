# Notatki i pytania — dostępność matek linii w dniach

## Potwierdzone decyzje
- Widok `QueenAvailabilityView` jest podwidokiem Hodowli matek, otwieranym z jej nagłówka; nie trafia do menu głównego.
- Domyślny zakres to 30 dni (dzień bieżący + 29), maksimum to 120 dni łącznie.
- Daty są lokalnymi stringami `YYYY-MM-DD`; używamy istniejących helperów `QueenRearing.Domain` i `model.currentDate`, bez konwersji UTC.
- `(N)` liczona z `emergenceAt`, a w razie braku z `graftedAt + emergenceDay`.
- `(UNC)` liczona jako `(N) + hatchingToMatingDays`; fallback `isolationAt + hatchingToMatingDays`.
- Licznik serii: `graftCount` → `acceptedCount` → `emergedCount`; brak śledzenia śmiertelności, wartości są planowane.
- Serie `ZAKONCZONA` są pomijane; daty przeszłe są ukrywane.
- Tabela grupuje po dniu i linii; kolumny data/linia/`(N)`/`(UNC)`/suma; szczegóły serii rozwijane.
- Filtr linii jest wielokrotny; brak wyboru = wszystkie linie.
- Eksport CSV jest opcjonalny i korzysta ze współdzielonego modułu CSV z `queen-rearing-csv-export`.
- Stan widoku (zakres, filtr, rozwinięcia) jest tylko sesyjny.

## Pytania rozstrzygnięte
- Czy „linia” ma być identyfikowana wyłącznie przez `breed ++ " " ++ line`, czy docelowo potrzebny jest stabilny identyfikator linii słownikowej? Na teraz etykieta tekstowa jest wystarczająca, ale zmiana nazwy linii w ustawieniach zmieni grupowanie.
- Czy serie `ZAPLANOWANA` bez przypisanej ramki/reproduktorki powinny być widoczne w tabeli jako „(brak linii)”, czy całkowicie pomijane? Przyjęto wiersz „(brak linii)”, aby nie tracić danych, ale warto potwierdzić z użytkownikiem.
- Czy eksport CSV ma być widoczny od razu, czy dopiero po wdrożeniu `queen-rearing-csv-export`? W specyfikacji jest opcjonalny, więc może zostać ukryty do czasu udostępnienia współdzielonego modułu.

## Przyjęte rozstrzygnięcia

- Grupowanie używa tekstowego klucza `breed ++ " " ++ line`; stabilny identyfikator linii nie jest potrzebny dla tego podglądu.
- Serie `ZAPLANOWANA` bez przypisanej linii są widoczne w grupie `(brak linii)`.
- Eksport CSV jest ukryty do czasu wdrożenia i udostępnienia wspólnego modułu z `queen-rearing-csv-export`.

## Notatki implementacyjne
- `Types.Core.ViewState` wymaga nowego wariantu `QueenAvailabilityView`; stan filtrów najlepiej trzymać w `Model` obok `queenRearingAnalyticsStartDate`/`EndDate`.
- Nowy moduł widoku (np. `Views.QueenAvailability`) powinien przyjmować `Translations` i `Model`, analogicznie do `Views.QueenRearing`.
- Do wyliczeń warto dodać czyste funkcje w `QueenRearing.Domain`, aby testować je bez HTML: zakres dat, mapa linii, lista wpisów dnia, suma.
- Należy zbudować `Dict` reproduktorek po `id` i `Dict` serii po `id`, aby uniknąć `O(n²)` przy łączeniu serii z liniami.
- Rozwinięcia wierszy można trzymać jako `List String` kluczy `data|linia` w `Model`; nie zapisywać w Firestore.
- Przy pustym `currentDate` widok powinien pokazać neutralny komunikat zamiast porównywać puste stringi.
- Testy jednostkowe umieścić obok istniejących testów `QueenRearing.Domain`; E2E dodać do scenariuszy hodowli matek.
