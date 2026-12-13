# ui-ux-commercial-hive-list

## Purpose

Widok uli w pasiece towarowej (`PasieczyskoTowarowe`) — lista uli jako karty z możliwością zmiany kolejności myszą i klawiaturą (strzałki), dodawania ula, ładowania większej liczby uli („Pokaż więcej”) oraz nawigacji powrotnej do listy pasieczysk.

## Stan obecny (analiza)

- Nagłówek: przycisk powrotu, tytuł pasieki, przycisk „Dodaj ula” — na wąskim ekranie może być ciasno.
- Karty uli w jednej kolumnie z `gap-15px` — dobrze na telefonie, rzadko na laptopie.
- Uchwyt przeciągania („⠿”) i przycisk usuwania („🗑️”) to małe przyciski kompaktowe — poniżej 44px celu dotykowego, trudne w obsłudze palcem.
- Reorder klawiaturowy (ArrowUp/Down) działa na całej karcie — dobre dla accessibility, ale niewidoczne dla użytkownika bez etykiety.
- Przycisk „Pokaż więcej” wyśrodkowany, sekundarny — na telefonie mógłby być szerszy.
- Brak widocznego stanu pustego dla pasieki bez uli (poza ogólnym stanem listy pasieczysk).

## Możliwości poprawy UI/UX

### Telefon
- Karty uli na pełną szerokość, jedna kolumna.
- Uchwyt przeciągania i przycisk usuwania jako wyraźne przycinki ≥ 44px z etykietami lub dobrze widocznymi ikonami.
- Przycisk „Pokaż więcej” na pełną szerokość karty.
- Dodatkowa informacja o dostępnym reorderze klawiaturowym (etykieta aria istnieje, warto widoczny skrót).

### Laptop
- Karty uli w siatce wielokolumnowej.
- Nagłówek z tytułem i akcjami w jednym wierszu.
- Formularz dodawania ula (modal) z polami obok siebie, gdzie ma sens.

## Requirements

### Requirement: Responsywny układ kart uli
Karty uli MUST układać się w jednej kolumnie na telefonie i w siatce wielokolumnowej na laptopie, bez poziomego przepełnienia.

#### Scenario: Karty uli na telefonie
- **WHEN** użytkownik otwiera widok uli pasieki towarowej na ekranie 375px
- **THEN** każda karta uła mieści się w szerokości ekranu
- **AND** poziomy pasek przewijania nie pojawia się

#### Scenario: Karty uli na laptopie
- **WHEN** użytkownik otwiera widok uli na ekranie 1280px
- **THEN** karty układają się w siatkę wielokolumnową z wyraźnymi odstępami

### Requirement: Akcje na karcie uła wygodne w dotyku
Uchwyt zmiany kolejności i przycisk usuwania na karcie uła MUST mieć cel dotykowy co najmniej 44px na telefonie i być wizualnie odróżnialne.

#### Scenario: Uchwyt przeciągania na telefonie
- **WHEN** użytkownik dotyka uchwytu przeciągania („⠿”) na karcie uła na ekranie 375px
- **THEN** karta jest gotowa do przestawienia (lub uruchamia się tryb przeciągania)
- **AND** uchwyt ma co najmniej 44px wysokości i wyraźny stan fokusu

#### Scenario: Przycisk usuwania uła na telefonie
- **WHEN** użytkownik dotyka przycisku usuwania uła na ekranie 375px
- **THEN** otwiera się potwierdzenie usunięcia
- **AND** przycisk ma styl destructive (czerwony), odróżnialny od akcji neutralnych

### Requirement: Przycisk „Pokaż więcej” dostępny na każdym ekranie
Przycisk ładowania kolejnych uli MUST być łatwy do kliknięcia i dotknięcia na telefonie oraz laptopie.

#### Scenario: Ładowanie więcej uli na telefonie
- **WHEN** użytkownik dotyka przycisku „Pokaż więcej” na ekranie 375px
- **THEN** kolejne ule są ładowane i dołączane do listy
- **AND** przycisk ma co najmniej 44px wysokości

### Requirement: Varroa subview switcher
Widok pasieki towarowej z dostępnym monitorowaniem warrozy SHALL pokazywać na górze przełącznik podwidoków „Ule” i „Monitorowanie warrozy”. Przełącznik SHALL używać spójnego z hodowlą matek wyglądu przycisków, SHALL być dostępny z klawiatury i SHALL mieć widoczny stan aktywny w trybie jasnym i ciemnym.

#### Scenario: Switcher on an eligible apiary
- **GIVEN** pasieka towarowa ma co najmniej jeden monitorowany ul, a globalne monitorowanie jest włączone
- **WHEN** użytkownik otworzy widok pasieki
- **THEN** nad listą uli widzi przyciski „Ule” i „Monitorowanie warrozy”
- **AND** aktywny podwidok jest wizualnie wyróżniony

#### Scenario: Keyboard navigation
- **WHEN** użytkownik porusza się po przełączniku klawiaturą
- **THEN** może przełączyć podwidok klawiszem Enter lub Space
- **AND** fokus jest widoczny w obu motywach

#### Scenario: Dark mode
- **GIVEN** włączony jest tryb ciemny
- **WHEN** użytkownik wyświetla przełącznik podwidoków
- **THEN** przyciski mają czytelny kontrast i wyraźny stan aktywny oraz fokus

### Requirement: Responsive varroa monitoring layout
Podwidok „Monitorowanie warrozy” SHALL mieścić panel dodawania pomiaru, wykres i legendę bez poziomego przepełnienia na telefonie oraz SHALL wykorzystywać dostępną szerokość na laptopie.

#### Scenario: Phone layout
- **WHEN** użytkownik otworzy podwidok monitorowania na ekranie 375px
- **THEN** panel pomiaru, wykres i legenda mieszczą się w szerokości ekranu
- **AND** poziomy pasek przewijania nie pojawia się
- **AND** elementy dotykowe mają co najmniej 44px wysokości

#### Scenario: Laptop layout
- **WHEN** użytkownik otworzy podwidok monitorowania na ekranie 1280px
- **THEN** wykres wykorzystuje szerokość treści, a legenda zawija się w czytelne wiersze
- **AND** panel pomiaru nie zasłania wykresu

#### Scenario: Legend on a narrow screen
- **WHEN** legenda zawiera wiele uli na wąskim ekranie
- **THEN** nazwy uli zawijają się bez ucinania
- **AND** każdy wpis pozostaje klikalny i czytelny
