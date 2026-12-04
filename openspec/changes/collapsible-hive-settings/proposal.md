# Proposal: Zwijane sekcje ustawień ula w widoku ula

## Why
Widok pojedynczego ula zawiera dużo pól konfiguracyjnych — typ ula, ramki, dane matki, NFC i ustawienia zaawansowane — które zajmują miejsce nad bieżącą pracą z ulem i notatkami. Na telefonie w terenie powoduje to długie przewijanie i utrudnia szybki dostęp do najważniejszych informacji. Zwijane sekcje, analogiczne do panelu Ustawień, poprawiają czytelność bez zmiany danych.

## What Changes
- Dodanie zwijanych sekcji w widoku szczegółów ula towarowego i ulika weselnego.
- Nowy stan sesyjny `expandedHiveSections : List String`; domyślnie wszystkie sekcje zwinięte.
- Podział pól na sekcje: „Dane ula”/„Dane ulika”, „Matka”, „NFC” oraz „Ustawienia zaawansowane”.
- Zachowanie akcji zapisu/anulowania poza zwijaną treścią (sticky footer), aby nie znikały po zwinięciu sekcji.
- Zwijanie nie może tracić niezapisanych danych ani wywoływać zapisu.
- Spójny wygląd z sekcjami Ustawień: jasnozielony przełącznik, `aria-expanded`, chevron, obsługa klawiatury i dotyku.
- Zachowanie spójności z BeeLog (Elm MVU, tryb jasny/ciemny `dark:`, i18n, testy `make elm_test`, `make e2e_test`).

## Decisions

### Zakres widoków
- Zmiana obejmuje `HiveDetailView` (ul towarowy) oraz `UlikDetailView` (ulik weselny). W obu widokach sekcje działają niezależnie.
- Edytor korpusów, lista notatek i pozostała bieżąca praca z ulem pozostają poza zwijanymi sekcjami, aby nie ukrywać najczęściej używanych elementów.
- Sekcje są prezentowane w kolejności: dane podstawowe, matka, NFC, ustawienia zaawansowane.

### Podział pól
- **Dane ula / Dane ulika**: nazwa, typ ula, typy ramek, liczba ramek, pojemność, nadstawka i liczba korpusów — czyli pola opisujące strukturę.
- **Matka**: obecność opalitka, kolor, numer oraz pozostałe dane matki.
- **NFC**: link NFC, kod/tag NFC i akcja kopiowania lub przypisania.
- **Ustawienia zaawansowane**: poławiacz pyłku, kolejność (`order`) oraz inne parametry techniczne, które nie są potrzebne w codziennej pracy.
- Jeżeli w danym widoku któreś pole nie występuje, sekcja nadal może być widoczna z pozostałymi polami; pusta sekcja nie jest renderowana.

### Stan i domyślne zachowanie
- Nowe pole `expandedHiveSections : List String` w `Model`, przechowujące stabilne klucze sekcji: `"data"`, `"queen"`, `"nfc"`, `"advanced"`.
- Domyślnie lista jest pusta, czyli wszystkie sekcje są zwinięte po wejściu w szczegóły ula lub ulika.
- Po opuszczeniu widoku szczegółów stan jest resetowany do pustej listy, aby kolejny ul lub ulik również zaczynał się od zwiniętych sekcji.
- Stan jest wyłącznie sesyjny — nie jest zapisywany w Firestore ani `localStorage`.
- Przełączanie sekcji nie modyfikuje danych ula; zmienia wyłącznie widoczność treści.

### Brak utraty danych
- Pola w widoku ula aktualizują model przy `onInput`/`onCheck`, więc zwinięcie sekcji nie może ich czyścić ani cofać.
- Jeżeli w danej sekcji istnieje edycja z jawnym zapisem/anulowaniem (np. edycja notatki), akcje te muszą pozostać widoczne poza zwijaną treścią.
- Zwijanie sekcji nie może wywoływać `Submit`/zapisu do Firestore ani komunikatu sukcesu.

### Akcje zapisu i anulowania
- Akcje zapisu/anulowania, jeśli występują, są umieszczone w pasku akcji poza zwijanymi sekcjami (np. sticky footer na dole widoku).
- Pasek akcji pozostaje widoczny niezależnie od stanu rozwinięcia sekcji.
- Na wąskich ekranach pasek nie zasłania pól formularza; treść ma dolny odstęp równy wysokości paska.

### Wygląd i dostępność
- Nagłówek sekcji jest przyciskiem z jasnozieloną powierzchnią, zgodnie z istniejącą stylistyką `settings-section-toggle`/`settings-secondary-action`.
- Przycisk ma `aria-expanded="true"` lub `"false"`, chevron `∧`/`∨` (lub równoważną ikonę) oraz `aria-controls` wskazujące identyfikator treści.
- Obsługa klawiatury: Enter/Space przełącza sekcję; fokus jest wyraźnie widoczny.
- Obszar aktywacji ma co najmniej 44 px wysokości, aby był wygodny dotykowo.
- W trybie ciemnym (`dark:`) nagłówek, chevron i treść zachowują czytelny kontrast.

### Testy
- Test jednostkowy w Elm: przełączanie `expandedHiveSections` dla każdej sekcji, niezależność sekcji, reset przy wejściu do szczegółów.
- Test E2E: zwinięcie i rozwinięcie sekcji, zachowanie wpisanej wartości po zwinięciu, brak zapisu przy zwijaniu, widoczność paska akcji.

## Capabilities

### New Capabilities
- `collapsible-hive-settings`: independently collapsible configuration sections in hive and mating-hive detail views.

### Modified Capabilities
- None.

## Impact
- Affected specs: `collapsible-hive-settings`; pośrednio `settings-and-user` (wzorzec zwijania) i `ui-component-standards` (spójność i dostępność).
- Affected code: `Types.Core` (`Model`, nowy komunikat), `Main.elm` (obsługa przełączania i resetu), `Views/HiveDetail.elm`, `Views/UlikDetail.elm`, `Ui/Components.elm` (wspólny nagłówek sekcji, jeśli trzeba), `I18n.elm`, style Tailwind `dark:`, testy `make elm_test` i `make e2e_test`.

## Pytania i odpowiedzi

- Czy sekcja „Ustawienia zaawansowane” ma zawierać także kolejność (`order`) widoczną tylko wtedy, gdy reordering jest dostępny, czy zawsze? Przyjęto zawsze, jeśli pole istnieje w widoku.
- Czy w widoku ulika sekcja „Dane ulika” ma obejmować również historię stanów, czy historia pozostaje poza sekcjami? Przyjęto, że historia pozostaje poza zwijanymi sekcjami jako bieżąca praca.
- Czy domyślne zwinięcie wszystkich sekcji jest wygodne dla nowych użytkowników, którzy mogą nie zauważyć pól? Można rozważyć jednorazową podpowiedź, ale nie jest częścią tej zmiany.

Rozstrzygnięcia: kolejność (`order`) trafia do ustawień zaawansowanych zawsze, gdy pole istnieje; historia stanów ulika pozostaje poza sekcjami. Wszystkie sekcje domyślnie zwinięte; jednorazowa podpowiedź nie wchodzi do tej zmiany.
