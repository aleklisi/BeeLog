# ui-ux-commercial-hive-list

## Purpose

Widok uli w pasiece towarowej (`PasieczyskoTowarowe`) — lista uli jako karty z możliwością zmiany kolejności myszą i klawiaturą (strzałki), dodawania ula, ładowania większej liczby uli („Pokaż więcej”) oraz nawigacji powrotnej do listy pasieczysk.

## Stan obecny (analiza)

- Nagłówek: przycisk powrotu, tytuł pasieki, przycisk „Dodaj ula” — na wąskim ekranie może być ciasno.
- Karty uli w jednej kolumnie z `gap-15px` — dobrze na telefonie, rzadko na laptopie.
- Cała karta jest obszarem przeciągania, ale dodatkowy widoczny uchwyt („⠿”) powiela tę interakcję i odstaje od listy pasieczysk.
- Reorder klawiaturowy (ArrowUp/Down) jest dostępny po ustawieniu fokusu na karcie; karta musi mieć widoczny fokus i instrukcję dostępną dla czytnika ekranu.
- Przycisk „Pokaż więcej” wyśrodkowany, sekundarny — na telefonie mógłby być szerszy.
- Brak widocznego stanu pustego dla pasieki bez uli (poza ogólnym stanem listy pasieczysk).

## Możliwości poprawy UI/UX

### Telefon
- Karty uli na pełną szerokość, jedna kolumna.
- Przeciąganie całej karty, tak jak na liście pasieczysk; bez osobnego uchwytu z sześcioma kropkami. Fokusowalna karta zachowuje reorder strzałkami, a usuwanie pozostaje osobną akcją.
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

### Requirement: Reorder i akcje na karcie ula
Karta ula MUST umożliwiać zmianę kolejności przez przeciąganie całej karty, bez dodatkowego widocznego uchwytu z sześcioma kropkami. Klawiaturowe strzałki góra/dół MUST pozostać dostępne po ustawieniu fokusu na karcie, a przycisk usuwania MUST pozostać osobną akcją z celem dotykowym co najmniej 44px na telefonie.

#### Scenario: Przeciąganie całej karty ula
- **WHEN** użytkownik przeciąga kartę ula nad inną kartę w tej samej pasiece
- **THEN** kolejność uli zmienia się zgodnie z pozycją upuszczenia, analogicznie do kart pasieczysk
- **AND** karta nie pokazuje osobnego uchwytu z sześcioma kropkami

#### Scenario: Reorder karty ula klawiaturą
- **WHEN** użytkownik ustawia fokus na karcie ula i naciska strzałkę w górę lub w dół
- **THEN** ul zmienia pozycję o jedno miejsce w danym kierunku
- **AND** fokus karty jest wyraźnie widoczny, a przycisk usuwania działa niezależnie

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
