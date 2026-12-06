# Notatki i pytania — zapotrzebowanie w widoku trutowska

## Fakt (AI-resolvable)

- `UlikWeselny` przechowuje `apiaryId`, `state`, `order`, `queen.breedLine`, `expectedHatchDate` i `expectedMatingDate` — źródło: `frontend/src/Types/Core.elm`.
- Lista `model.uliki` w widoku trutowska zawiera uliki aktywnego trutowiska; ładowanie odbywa się przez port `jsLoadUliki` — źródło: `frontend/src/Main.elm`, `frontend/src/index.js`.
- Stan `pusty_ulik` jest jedynym istniejącym stanem odpowiadającym pustemu ulikowi; nie ma osobnego stanu PUNC w modelu — źródło: `frontend/src/Types/Core.elm`.
- `Ui.collapsibleSection` zapewnia `aria-expanded`, `aria-controls`, 44 px wysokości przycisku i ukrywanie treści bez usuwania jej z DOM — źródło: `frontend/src/Ui/Components.elm`.
- Istniejące helpery `parseDate` i `dateToDays` obsługują daty w formacie `YYYY-MM-DD` — źródło: `frontend/src/Types/Helpers.elm`.

## Potwierdzone decyzje

- Obliczenia zapotrzebowania są w całości po stronie klienta, w czystym module `Types.TrutowskZapotrzebowanie`; brak zmian backendu i Firestore.
- Liczba matek jest wymagana i musi być dodatnią liczbą całkowitą; w wersji 1 nie ogranicza liczby zwracanych ulików.
- *(Zastąpiona)* Filtr linii matek działa jako dokładne dopasowanie do `queen.breedLine`; puste pole oznacza wszystkie linie.
- Tryb wyszukiwania jest wymagany i początkowo pusty, aby walidacja była osiągalna.
- PUNC jest widoczne i stosowane wyłącznie w trybie szukania matek unasiennionych czerwiących (korzysta ze dedykowanego stanu `"punc"`).
- Sekcja „Zapotrzebowanie” znajduje się na liście trutowisk (`Views.ApiaryList`) bezpośrednio pod nagłówkiem z przyciskiem „Dodaj pasieczysko” i nad listą pasieczysk; przeszukuje uliki wszystkich trutowisk w `model.apiaries`.
- Formularz nie filtruje po linii matek; na liście wyników przy każdym uliku z matką (`hasQueen`) wyświetlana jest informacja `Rasa i linia matki: <breedLine>`, a w widoku płaskim również `Trutowisko: <nazwa>`.
- W widoku pogrupowanym po `apiaryId` nagłówek grupy wyświetla samą nazwę pasieczyska (bez przedrostka `Grupa: `).
- Każdy wiersz wyniku jest klikalnym przyciskiem `ui-btn-secondary` nawigującym do `UlikDetailView` wybranego ulika (z zasileniem `model.uliki` z `model.apiaries` i wywołaniem `jsLoadUliki`).
- Sortowanie ulików oraz wyników: `expectedHatchDate` rosnąco, brak daty na końcu, stabilnie po `order`, a następnie `id`.
- Stan rozwinięcia sekcji, wprowadzone wartości i wyniki są tylko w modelu Elm; brak zapisu w localStorage i Firestore.
- Nieudane wyszukiwanie czyści poprzednie wyniki i ukrywa panel wyników; udane wyszukiwanie bez trafień pokazuje jawny komunikat o braku dopasowań.
- *(Zastąpiona)* PUNC tymczasowo korzysta ze stanu `pusty_ulik`, dopóki zmiana `mating-hive-pnu-punc-states` nie doda rozróżnienia PNU/PUNC.

## Rozstrzygnięte pytania

- **Czy liczba matek ma ograniczać listę wyników?** W wersji 1 nie; pole służy do walidacji wejścia i przyszłej logiki. Decyzja produktowa może dodać obcinanie listy bez zmiany kontraktu UI.
- **Czy grupowanie ma obejmować wiele trutowisk?** Tak, jeśli dane są dostępne, ale obecny widok ładuje uliki tylko aktywnego trutowiska. Grupowanie i sumy są gotowe na wiele grup bez dodatkowych zapytań.
- **Co pokazać przy braku dopasowań?** Jawny komunikat „Brak pasujących ulików” zamiast pustego panelu.
- **Czy wynik ma być liczony jako brakujące matki względem stanu?** Nie w wersji 1; wynik to lista kwalifikujących się ulików z powodem dopasowania. Ewentualna formuła bilansu wymaga osobnej decyzji produktowej.

## Otwarte pytania (nieblokujące)

- **Limit wyników:** czy `liczba matek` ma ograniczać listę do N pierwszych ulików? Właściciel: produkt. Wpływ: tylko warstwa prezentacji/logiki po filtrowaniu; nie blokuje wdrożenia.
- **Wiele trutowisk w jednym widoku:** czy w przyszłości ładować uliki wszystkich trutowisk, aby grupowanie miało wiele grup? Właściciel: produkt. Wpływ: dodatkowe zapytania/porty; nie blokuje wdrożenia.
- **Rozróżnienie PNU/PUNC:** po wdrożeniu `mating-hive-pnu-punc-states` zaktualizować mapowanie stanów w module zapotrzebowania. Właściciel: development. Wpływ: trafność wyników PUNC; nie blokuje obecnej wersji.

## Ocena obszarów grill-me

- **Zachowanie produktu i przepływ:** sekcja zwijana, walidacja liczby i trybu, opcjonalna linia, grupowanie i PUNC opisane scenariuszami; brak blokujących luk.
- **Model danych i Firestore:** bez zmian schematu i zapisów; dane tylko odczytywane z już załadowanego modelu.
- **Uprawnienia i bezpieczeństwo:** brak nowych zapytań i danych wrażliwych; widok dostępny w istniejącym module trutowisk.
- **Przypadki brzegowe i błędy:** obsłużone brak liczby, liczba ≤ 0, brak trybu, brak dopasowań, brak daty wygryzienia i duplikaty dat.
- **Offline/PWA/mobile/dark mode:** brak nowych zapisów sieciowych; układ jednokolumnowy, style ciemne i jasne, przycisk 44 px.
- **Wydajność i koszt:** obliczenia w pamięci na małej liście ulików; brak dodatkowych odczytów Firestore.
- **Testy i kryteria akceptacji:** testy jednostkowe modułu i sortowania oraz test E2E pokrywają toggle, walidację, tryby, grupowanie, PUNC i sortowanie.
