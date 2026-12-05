# Proposal: Jedna zwijana sekcja ustawień ula w widoku ula

## Why
Widok pojedynczego ula zawiera dużo pól konfiguracyjnych — typ ula, ramki, dane matki, NFC i ustawienia zaawansowane — które zajmują miejsce nad bieżącą pracą z ulem i notatkami. Na telefonie w terenie powoduje to długie przewijanie i utrudnia szybki dostęp do najważniejszych informacji. Zwijane sekcje, analogiczne do panelu Ustawień, poprawiają czytelność bez zmiany danych.

## What Changes
- Dodanie jednej zwijanej sekcji „Ustawienia” w widoku szczegółów ula towarowego i ulika weselnego.
- Jedno przełączenie pokazuje lub ukrywa wszystkie ustawienia w danym widoku jednocześnie.
- Wszystkie pola konfiguracyjne, w tym dane ula/ulika, matki, NFC i ustawienia zaawansowane, należą do tej sekcji.
- Zachowanie akcji zapisu/anulowania poza zwijaną treścią (sticky footer), aby nie znikały po zwinięciu sekcji.
- Zwijanie nie może tracić niezapisanych danych ani wywoływać zapisu.
- Spójny wygląd z sekcjami Ustawień: jasnozielony przełącznik, `aria-expanded`, chevron, obsługa klawiatury i dotyku.
- Zachowanie spójności z BeeLog (Elm MVU, tryb jasny/ciemny `dark:`, i18n, testy `make elm_test`, `make e2e_test`).

## Decisions

### Aktualizacja decyzji — 2026-12-05
- **Zastępuje wcześniejszy podział na niezależne sekcje:** w każdym widoku jest jeden nagłówek „Ustawienia”, który pokazuje lub ukrywa wszystkie pola konfiguracyjne naraz.
- Jedna sesyjna wartość `expandedHiveSections` używa klucza `"settings"`; pozostałe decyzje o braku persystencji, braku zapisu podczas zwijania i pozostawieniu pracy operacyjnej poza ustawieniami zachowują ważność.
- Daty uliku są ustawieniami i należą do wspólnej sekcji. Oś czasu, historia i akcje zmiany stanu pozostają poza nią.

### Zakres widoków
- Zmiana obejmuje `HiveDetailView` (ul towarowy) oraz `UlikDetailView` (ulik weselny). **Zastąpiono wcześniejszą decyzję o niezależnych sekcjach:** każdy widok ma jeden wspólny przełącznik.
- Edytor korpusów, lista notatek i pozostała bieżąca praca z ulem pozostają poza zwijanymi sekcjami, aby nie ukrywać najczęściej używanych elementów.
- Dawny podział grup (dane, matka, NFC, ustawienia zaawansowane) opisuje zawartość jednego panelu; nie tworzy osobnych nagłówków.

### Zawartość ustawień
- Jedna sekcja „Ustawienia” obejmuje wszystkie pola konfiguracyjne dostępne w danym widoku, w tym nazwę i typ, parametry ramek, dane matki, NFC, terminy oraz parametry zaawansowane.
- Sekcja nie jest dzielona na osobne nagłówki ani przełączniki.
- Bieżące działania operacyjne, edytor korpusów, notatki oraz historia i przejścia stanów ulika pozostają poza sekcją.

### Stan i domyślne zachowanie
- Pole `expandedHiveSections : List String` w `Model` przechowuje wyłącznie klucz `"settings"`.
- Domyślnie lista jest pusta, czyli sekcja ustawień jest zwinięta po wejściu w szczegóły ula lub ulika.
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
- Test jednostkowy w Elm: przełączanie jedynego klucza `settings` oraz reset przy wejściu do szczegółów.
- Test E2E: jeden nagłówek w obu widokach, wspólne zwijanie/rozwijanie, zachowanie wpisanej wartości i brak zapisu.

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
