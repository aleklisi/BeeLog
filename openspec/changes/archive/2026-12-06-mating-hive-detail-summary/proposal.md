# Proposal: Stałe podsumowanie operacyjne w szczegółach ulika weselnego

## Why

W widoku szczegółów ulika weselnego oś czasu cyklu matki, spodziewane terminy oraz kolor opalitka są ukryte w zwijanej sekcji „Ustawienia”. Po wejściu w ulik użytkownik widzi więc bieżący stan, ale musi rozwijać ustawienia, aby sprawdzić najważniejsze informacje o cyklu matki. Dodatkowe nagłówki „Dane Uliku Weselnego” i „Stan i Matka Pszczela” zwiększają szum w tym widoku.

## What Changes

- Oś czasu cyklu matki jest renderowana bezpośrednio nad przełącznikiem „Ustawienia” i pozostaje widoczna niezależnie od tego, czy ustawienia są zwinięte.
- Pod przełącznikiem „Ustawienia”, poza jego zwijaną treścią, pojawia się stale widoczne podsumowanie tylko do odczytu: spodziewany termin wygryzienia, spodziewany termin unasiennienia oraz kolor i numer opalitka, gdy matka ma opalitek.
- Edytowalne pola dat i opalitka pozostają w „Ustawieniach”; podsumowanie nie tworzy nowych edytorów ani zapisów.
- Z widoku usunięte zostają nagłówki „Dane Uliku Weselnego” oraz „Stan i Matka Pszczela”; ich treść i akcje pozostają bez zmian.
- Odstęp między bieżącym stanem a pierwszym przyciskiem zmiany stanu staje się równy odstępowi między kolejnymi przyciskami zmiany stanu.
- Zakres ogranicza się do `UlikDetailView` (ulik weselny); widok ula towarowego oraz model danych i Firestore pozostają bez zmian.

## Capabilities

### New Capabilities

Brak. Zmiana doprecyzowuje zachowanie istniejącej zwijanej sekcji ustawień w widoku ulika weselnego.

### Modified Capabilities

- `collapsible-hive-settings`: w widoku ulika weselnego oś czasu oraz podsumowanie terminów i opalitka są widoczne poza zwijaną treścią, a widok nie zawiera dodatkowych nagłówków grup.

## Decisions

1. **Wybrano wariant A podsumowania:** stale widoczne podsumowanie jest tylko do odczytu i zawiera spodziewany termin wygryzienia, spodziewany termin unasiennienia, kolor opalitka oraz numer opalitka. Edytowalne pola pozostają w „Ustawieniach”.
2. **Oś czasu nad ustawieniami:** „Oś czasu cyklu matki:” jest renderowana bezpośrednio nad przełącznikiem „Ustawienia”, a nie w jego treści.
3. **Podsumowanie pod ustawieniami:** podsumowanie jest renderowane bezpośrednio pod przełącznikiem „Ustawienia” i poza elementem zwijanej treści.
4. **Zakres tylko ulik weselny:** zmiana dotyczy wyłącznie `UlikDetailView`; `HiveDetailView` nie jest modyfikowany.
5. **Usunięte nagłówki:** „Dane Uliku Weselnego” i „Stan i Matka Pszczela” znikają z widoku, ale ich treść, bieżący stan i akcje zmiany stanu pozostają.
6. **Odstęp akcji:** odległość między bieżącym stanem a pierwszym przyciskiem zmiany stanu jest taka sama jak odległość między kolejnymi przyciskami zmiany stanu.
7. **Brak zmian danych:** podsumowanie korzysta tylko z istniejących wartości modelu; nie dodaje pól, odczytów ani zapisów do Firestore i nie zmienia uprawnień.
8. **Puste wartości:** brak daty jest prezentowany czytelnym placeholderem, a brak opalitka jest komunikowany jako „Brak opalitka” zamiast pustego koloru i numeru.

## Pytania i odpowiedzi

- **Co ma zawierać stale widoczne pole pod ustawieniami?** Wybrano podsumowanie tylko do odczytu z terminem wygryzienia, terminem unasiennienia, kolorem i numerem opalitka; edycja pozostaje w ustawieniach.
- **Czy zmiana dotyczy też ula towarowego?** Nie; zakres obejmuje wyłącznie ulik weselny.
- **Czy usunięcie nagłówków usuwa też ich treść?** Nie; usuwane są wyłącznie napisy nagłówków, a bieżący stan, akcje i pola pozostają.

## Impact

- Kod: `frontend/src/Views/UlikDetail.elm`, `frontend/src/I18n.elm` (nowe etykiety podsumowania), testy `frontend/tests/UlikDetailTest.elm` i `e2e/mating-apiaries.spec.js`.
- Specyfikacja: istniejąca `openspec/specs/collapsible-hive-settings/spec.md` otrzymuje deltę.
- Brak wpływu na model danych, Firestore, uprawnienia, offline/PWA i koszt operacji sieciowych.
