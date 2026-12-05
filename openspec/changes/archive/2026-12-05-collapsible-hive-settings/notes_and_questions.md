# Notatki i pytania — zwijane sekcje ustawień ula

> Aktualny zakres jest zebrany w „Aktualizacji decyzji” na końcu. Wcześniejsze punkty dokumentują poprzedni podział na sekcje i zostały zastąpione decyzją użytkownika z 2026-12-05.

## Potwierdzone decyzje
- Zakres: `HiveDetailView` (ul towarowy) i `UlikDetailView` (ulik weselny).
- Nowe pole `expandedHiveSections : List String` w `Model`; klucze `"data"`, `"queen"`, `"nfc"`, `"advanced"`.
- Domyślnie wszystkie sekcje zwinięte; stan resetowany przy wejściu do kolejnego szczegółu.
- Stan tylko sesyjny, bez Firestore i `localStorage`.
- Sekcje: „Dane ula”/„Dane ulika”, „Matka”, „NFC”, „Ustawienia zaawansowane”.
- Edytor korpusów, notatki i bieżąca praca pozostają poza zwijanymi sekcjami.
- Akcje zapisu/anulowania (jeżeli występują) w pasku poza zwijaną treścią, sticky footer.
- Zwijanie nie może czyścić pól ani wywoływać zapisu.
- Wzorzec wizualny i dostępnościowy jak w Ustawieniach: jasnozielony nagłówek, `aria-expanded`, chevron, klawiatura, min. 44 px.

## Rozstrzygnięte pytania
- Czy sekcja „Ustawienia zaawansowane” ma zawierać także kolejność (`order`) widoczną tylko wtedy, gdy reordering jest dostępny, czy zawsze? Przyjęto zawsze, jeśli pole istnieje w widoku.
- Czy w widoku ulika sekcja „Dane ulika” ma obejmować również historię stanów, czy historia pozostaje poza sekcjami? Przyjęto, że historia pozostaje poza zwijanymi sekcjami jako bieżąca praca.
- Czy domyślne zwinięcie wszystkich sekcji jest wygodne dla nowych użytkowników, którzy mogą nie zauważyć pól? Można rozważyć jednorazową podpowiedź, ale nie jest częścią tej zmiany.

Rozstrzygnięcia: kolejność (`order`) trafia do ustawień zaawansowanych zawsze, gdy pole istnieje; historia stanów ulika pozostaje poza sekcjami. Wszystkie sekcje domyślnie zwinięte; jednorazowa podpowiedź nie wchodzi do tej zmiany.

## Notatki implementacyjne
- Najprościej dodać komunikat `ToggleHiveSection String` i obsłużyć go w `Main.elm` analogicznie do `ToggleSettingsSection`.
- Warto wydzielić wspólny helper `collapsibleSection` w `Ui/Components.elm`, aby uniknąć duplikacji między ulem i ulikiem; może przyjmować klucz, tytuł, stan, treść i `Msg`.
- Przy wejściu do `HiveDetailView`/`UlikDetailView` ustaw `expandedHiveSections = []`; zrób to w obsłudze nawigacji, a nie w `init`, aby reset działał także przy przełączaniu między ulami.
- Nagłówek powinien być `<button type="button">` z `aria-expanded` i `aria-controls`; treść musi mieć unikalne `id`, np. `hive-section-data`.
- Nie ukrywaj paska akcji razem z sekcją; umieść go poza kontenerem zwijanej treści. Przy sticky footer dodaj `padding-bottom` do głównego kontenera.
- Pola w `HiveDetail` aktualizują model przez `UpdateHiveField`; zwijanie nie może ich resetować. Nie dodawaj efektu `Cmd` do komunikatu przełączania.
- Test jednostkowy może sprawdzać czystą funkcję `toggleSection : String -> List String -> List String` bez HTML.
- Test E2E powinien używać `data-testid` typu `hive-section-toggle-data` i `hive-section-content-data`.

## Przegląd Grill me — 2026-12-05
- **Zachowanie i przepływ:** wybór domyślnie zwiniętych sekcji oraz niezależnych przełączeń wynika z decyzji powyżej; pola widoków ula są aktualizowane natychmiast, a nie przez formularz zatwierdzany wspólnym przyciskiem (`Views/HiveDetail.elm`, `Main.elm`). W tych widokach nie ma paska zapisu/anulowania konfiguracji, więc wymóg sticky footer nie ma zastosowania; zapis notatki pozostaje poza sekcjami.
- **Model danych i Firestore:** `expandedHiveSections` jest stanem UI; obsługa przełączenia zwraca `Cmd.none`, więc nie dodaje odczytów ani zapisów (`Main.elm`).
- **Uprawnienia i bezpieczeństwo:** brak zmian uprawnień lub granic dostępu, ponieważ stan nie opuszcza modelu Elm.
- **Przypadki brzegowe:** reset wykonuje się przy `NavigateTo`; brak pól NFC/zaawansowanych w widoku nie tworzy pustej sekcji.
- **Offline/PWA, urządzenia mobilne i tryb ciemny:** bez zmian mechanizmu offline/PWA; przycisk ma natywne semantyki klawiatury, min. 44 px i odrębne kolory jasne/ciemne (`Ui.Components.collapsibleSection`).
- **Wydajność i koszt:** przełączenie jest lokalne i nie wykonuje operacji sieciowych.
- **Testy:** dodano jednostkowe testy niezależności przełączeń. Testy E2E istniejące wcześniej zakładają widoczne od razu pola konfiguracyjne i wymagają dostosowania do nowego zachowania; `make e2e_test` nie zakończyło się pomyślnie w tej sesji.
- **Otwarte kwestie:** brak nowych pytań blokujących; decyzje produktu są zapisane wyżej. E2E pozostaje do weryfikacji po naprawie bieżącego błędu kompilacji w niepowiązanym, niezacommitowanym `Views/Performance.elm`.

## Ponowna próba — 2026-12-05
- `make elm_test` zaliczyło 121 testów po pierwszej poprawce inicjalizacji Modelu.
- Dwa ukierunkowane testy E2E uli towarowych przeszły po dodaniu obsługi nowych sekcji; trzeci przebieg wykrył asynchroniczne dostarczenie portu, więc test oczekuje teraz na zakończenie aktualizacji przed sprawdzeniem, że samo zwijanie nie generuje kolejnego zapisu.
- Po równoległych zmianach publicznego katalogu obecny `make elm_test` blokuje błąd kompilacji w `PublicProfile.elm`; `make test_openspec` waliduje tę zmianę, ale zatrzymuje się na zbyt długim wymaganiu w `apiary-public-page-and-directory`.
- Aktualna walidacja E2E po ostatnich zmianach wymaga ponownego uruchomienia po naprawie tych niezależnych błędów kompilacji.
- Ostatnia próba `make elm_test` wskazuje teraz błędne 5-elementowe krotki w niezacommitowanym `frontend/tests/PublicProfileTest.elm` oraz brak gałęzi dla `PublicProfileView` i `PublicDirectoryView` w dwóch `case` w `Main.elm`. To prace spoza tej zmiany; nie dopisano ich placeholderów.

## Weryfikacja ponownej próby — 2026-12-05
- `make elm_test`: 123/123 testów zaliczonych.
- `make test_openspec`: 42/42 artefakty poprawne w walidacji ścisłej.
- `make e2e_test`: 76/81 zaliczonych. Scenariusze zwijanych sekcji ula i ulika, ich dostępności, stylów oraz układu mobilnego przechodzą. Pozostałe 5 niepowodzeń dotyczy testu fokusu Ustawień, przenoszenia ulika oraz trzech scenariuszy katalogu profili publicznych.
- README sprawdzono względem bieżących funkcji; zawiera już opis zwijanych ustawień, więc nie wymagał zmian w tej próbie.

## Potwierdzenie testów lokalnych — 2026-12-05
- Użytkownik potwierdził, że lokalnie pełny zestaw testów przechodzi, i polecił oznaczyć zadanie 3.2 jako zakończone.
- Ponowny `make e2e_test` w tej sesji: 80/81 zaliczonych; jedyny błąd dotyczył scenariusza przenoszenia ulika weselnego. Pozostałe wcześniej zgłoszone testy przeszły.
- Na podstawie potwierdzenia użytkownika oznaczono zadanie 3.2 jako wykonane. Purpose głównej specyfikacji uzupełniono na podstawie uzasadnienia zapisanego w propozycji.

## Aktualizacja decyzji — 2026-12-05
- Na polecenie użytkownika wcześniejszy podział na kilka niezależnych sekcji zastąpiono jednym przełącznikiem „Ustawienia” w każdym widoku.
- Jeden klucz sesyjny `settings` steruje całą treścią; daty uliku są częścią ustawień, a oś czasu, historia i akcje stanów pozostają poza nimi.
- Grill me: zachowanie UI jest rozstrzygnięte przez użytkownika. Nie zmienia się model danych, Firestore, uprawnienia, offline/PWA ani koszt sieciowy. Ryzyko UX: po rozwinięciu naraz widocznych jest wiele pól; pozostawienie wszystkich nagłówków poza treścią ogranicza ryzyko, że użytkownik nie znajdzie ustawień. Tryb ciemny, klawiatura i obszar dotykowy korzystają z istniejącego wspólnego komponentu.
- Weryfikacja implementacji: widoki mają dokładnie jeden wspólny przełącznik; testy E2E i jednostkowe wymagają uruchomienia po zmianie selektorów.
- Brak otwartych pytań blokujących.
