# Notatki i pytania — zwijane sekcje ustawień ula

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
