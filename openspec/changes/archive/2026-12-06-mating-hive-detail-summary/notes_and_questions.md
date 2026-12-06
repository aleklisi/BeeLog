# Notatki i pytania — stałe podsumowanie w szczegółach ulika weselnego

## Potwierdzone decyzje

1. Stale widoczne podsumowanie pod przełącznikiem „Ustawienia” jest tylko do odczytu i zawiera spodziewany termin wygryzienia, spodziewany termin unasiennienia oraz kolor i numer opalitka (gdy matka ma opalitek). Edytowalne pola pozostają w ustawieniach.
2. Oś czasu cyklu matki jest renderowana bezpośrednio nad przełącznikiem „Ustawienia”, poza zwijaną treścią.
3. Podsumowanie jest renderowane bezpośrednio pod przełącznikiem „Ustawienia”, poza zwijaną treścią.
4. Zakres dotyczy wyłącznie `UlikDetailView`; `HiveDetailView` nie jest zmieniany.
5. Nagłówki „Dane Uliku Weselnego” i „Stan i Matka Pszczela” są usuwane; bieżący stan, akcje i pola pozostają.
6. Odstęp między bieżącym stanem a pierwszym przyciskiem zmiany stanu jest równy odstępowi między kolejnymi przyciskami zmiany stanu.
7. Brak nowych pól, odczytów i zapisów Firestore; podsumowanie korzysta z istniejącego modelu.
8. Brak daty jest pokazywany jako „-”, a brak opalitka jako „Brak opalitka”.

## Fakty rozstrzygnięte przez AI (ze źródłami)

- **Obecne miejsce osi czasu:** `frontend/src/Views/UlikDetail.elm` wywołuje `ulikTimelineView` wewnątrz listy treści przekazywanej do `Ui.collapsibleSection`; to powoduje ukrywanie osi czasu po zwinięciu ustawień.
- **Mechanizm zwijania:** `frontend/src/Ui/Components.elm` (`collapsibleSection`) ukrywa treść przez `hidden (not expanded)`, więc oś czasu i podsumowanie umieszczone poza tą funkcją pozostaną widoczne.
- **Istniejące nagłówki:** `frontend/src/Views/UlikDetail.elm` zawiera `h3` z tekstami „Dane Uliku Weselnego” i „Stan i Matka Pszczela”.
- **Odstęp akcji:** kontener przycisków zmiany stanu w `UlikDetail.elm` używa `gap: 8px`; tę samą wartość można zastosować między bieżącym stanem a pierwszym przyciskiem.
- **Dane podsumowania:** `frontend/src/Types/Core.elm` przechowuje `expectedHatchDate`, `expectedMatingDate` oraz `queen.hasOpalit`, `queen.color`, `queen.number`; nie trzeba zmieniać modelu.
- **Etykiety i18n:** `frontend/src/I18n.elm` zawiera już tłumaczenia „Spodziewany termin wygryzienia:”, „Spodziewany termin unasiennienia (+10 dni):”, „Kolor Opalitka:”, „Numer Opalitka:” i „Oś czasu cyklu matki:”.
- **Brak zapisu przy zwijaniu:** przełączanie ustawień zmienia wyłącznie stan UI (`expandedHiveSections`) i nie wywołuje `UpdateUlikField` ani zapisu Firestore; zmiana układu nie może tego zmienić.
- **Istniejące testy E2E:** `e2e/mating-apiaries.spec.js` używa `ulik-section-toggle-settings` i sprawdza, że `ulik-section-content-settings` jest ukryta przy zwiniętych ustawieniach; nowe elementy powinny dostać własne `data-testid`.

## Przegląd Grill me — 2026-12-05

- **Zachowanie produktu i przepływ:** decyzja użytkownika wybiera wariant A — podsumowanie tylko do odczytu pod ustawieniami, oś czasu nad ustawieniami, edycja bez zmian w środku. Usunięcie nagłówków i równy odstęp akcji są wprost wskazane przez użytkownika. Brak sprzeczności z `collapsible-hive-settings`, bo wszystkie pola konfiguracyjne nadal należą do sekcji „Ustawienia”, a nowe elementy są prezentacyjne.
- **Model danych i Firestore:** bez zmian. Podsumowanie czyta istniejące pola modelu; nie dodaje kolekcji, dokumentów ani zapisów.
- **Uprawnienia i bezpieczeństwo:** bez zmian; widok korzysta z tych samych danych i akcji co dotychczas.
- **Przypadki brzegowe i stany błędów:** brak daty i brak opalitka mają jawne placeholdery; podsumowanie nie jest edytowalne; usunięcie nagłówków nie usuwa treści.
- **Offline, PWA, urządzenia mobilne i tryb ciemny:** brak nowego mechanizmu offline/PWA; nowe elementy korzystają z istniejących kolorów trybu ciemnego i muszą zawijać się bez poziomego przewijania na wąskim ekranie.
- **Wydajność i koszt:** brak dodatkowych odczytów i zapisów; zmiana jest czysto renderująca.
- **Testy i kryteria akceptacji:** E2E sprawdza widoczność osi czasu i podsumowania przy zwiniętych ustawieniach, brak usuniętych nagłówków oraz obecność stanu i akcji; test jednostkowy obejmuje logikę formatowania, jeśli zostanie wydzielona.

## Otwarte pytania

- Brak pytań blokujących.
- **Odroczone, nieblokujące:** czy analogiczne podsumowanie ma powstać dla ula towarowego (`HiveDetailView`)? Właściciel: produkt. Wpływ: poza zakresem tej zmiany; ewentualna osobna propozycja.
