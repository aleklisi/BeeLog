# ui-ux-mating-apiary-list

## Purpose

Widok trutowiska (lista ulików weselnych, `Trutowisko`) — lista ulików jako karty z filtrem stanu, przełącznikiem „Tylko wymagające akcji”, przyciskiem dodania ułika, oś czasu cyklu matki na każdej karcie, alertami uwagi oraz sekcją Zapotrzebowanie (obliczanie zapotrzebowania na matki Across all mating apiaries).

## Stan obecny (analiza)

- Nagłówek: powrót, tytuł trutowiska, przycisk „Wydajność unasienniania” — na wąskim ekranie drugi przycisk może zawijać się nieestetycznie obok tytułu.
- Sterowanie: przycisk „Dodaj ulik”, checkbox „Tylko wymagające akcji” i selektor stanu w jednym wierszu `flex space-between` z `flex-wrap` — na bardzo wąskich ekranach selektor i checkbox mogą się ściskać.
- Karty ulików w jednej kolumnie — dobrze na telefonie; na laptopie jedna wąska kolumna marnuje miejsce.
- Mały przycisk alertu „!” (22px, mały padding) — poniżej celu 44px.
- Oś czasu cyklu matki jako pasek absolutnie pozycjonowany z etykietami 10px — na telefonie wąska, na laptopie może być zbyt wąska względem kontenera karty.
- Sekcja Zapotrzebowanie: input liczby matek, selektor trybu, checkbox grouping/punc, przycisk wyszukaj, wyniki płaskie i grupowane — input i selektor mają `width: 100%` (dobrze na telefonie), wyniki jako przyciski `ui-btn-secondary` pełnej szerokości — dobrze, ale na laptopie wąska kolumna wyników.
- Puste stany dla braku ulików/filtru obecne i czytelne.

## Możliwości poprawy UI/UX

### Telefon
- Sterowanie w jednym wierszu z zawijaniem lub dwoma wierszami na wąskich ekranach.
- Karty ulików na pełną szerokość, alerty i akcje (≥44px) wyraźne.
- Oś czasu skalowana do szerokości karty, etykiety czytelne.
- Sekcja Zapotrzebowanie na pełną szerokość, wyniki jako karta/przyciski łatwe w dotknięciu.

### Laptop
- Karty ulików w siatce wielokolumnowej (2–4 kolumny).
- Sterowanie w jednym wierszu obok tytułu.
- Sekcja Zapotrzebowanie z polami obok siebie i szerokimi wynikami.

## Requirements

### Requirement: Responsywny układ kart ulików i sterowania
Karty ulików MUST układać się w jednej kolumnie na telefonie i w siatce wielokolumnowej na laptopie; sterowanie (dodaj ulik, filtry) MUST mieścić się na wąskim ekranie bez nakładania się.

#### Scenario: Karty ulików na telefonie
- **WHEN** użytkownik otwiera trutowisko na ekranie 375px
- **THEN** każda karta uлика mieści się w szerokości ekranu
- **AND** poziomy pasek przewijania nie pojawia się

#### Scenario: Karty ulików na laptopie
- **WHEN** użytkownik otwiera trutowisko na ekranie 1280px
- **THEN** karty układają się w siatkę wielokolumnową

#### Scenario: Sterowanie na wąskim ekranie
- **WHEN** użytkownik otwiera trutowisko na ekranie 375px
- **THEN** przycisk „Dodaj ulik”, checkbox i selektor stanu są w pełni widoczne i nie nachodzą na siebie
- **AND** etykiety selektorów nie są przycinane

### Requirement: Akcje i alerty na karcie ułika wygodne w dotyku
Alert uwagi („!”), przeniesienie, edycja i usunięcie ułika MUST mieć cel dotykowy co najmniej 44px na telefonie.

#### Scenario: Alert uwagi na telefonie
- **WHEN** użytkownik dotyka przycisku alertu na karcie ułika na ekranie 375px
- **THEN** wyświetla się lista powodów wymagających akcji
- **AND** przycisk ma co najmniej 44px wysokości

### Requirement: Oś czasu cyklu matki czytelna na każdym ekranie
Oś czasu z terminami wygryzienia, unasiennienia i terminem 30 dni MUST być czytelna na telefonie (wąski pasek) i laptopie (szeroki pasek), z wyraźną linią „teraz”.

#### Scenario: Oś czasu na telefonie
- **WHEN** karta ułika ma oś czasu na ekranie 375px
- **THEN** pasek osi czasu mieści się w karcie i wszystkie odcinki kolorów są widoczne
- **AND** znacznik „teraz” jest wyraźny
