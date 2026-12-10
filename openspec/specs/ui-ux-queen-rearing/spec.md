# ui-ux-queen-rearing

## Purpose

Hodowla matek (`QueenRearing`) — centralny widok z listą partii hodowlanych, szczegółami partii, kalendarzem pracy, analizą wydajności, komasowaniem partii i eksportem do Trello. Najbardziej gęsty pod kątem danych widok w aplikacji.

## Stan obecny (analiza)

- Lista partii z filtrem wyszukiwania i statusu — na telefonie prawdopodobnie jedna wąska kolumna; na laptopie siatka lub tabela.
- Szczegóły partii: formularz partii, sekcja Trello (przyciski eksportu, wybór tablicy i list) — inline klasy Tailwind niestandardowe (`qr-custom-btn`), przyciski Trello małe (px-3 py-1.5, text-xs) — poniżej 44px na telefonie.
- Kalendarz pracy — harmonogram dni (0, starter, izolacja, wygryzienie) w wierszu `min-width: 580px` z `overflow-x: auto` — na telefonie przewijanie poziome tylko w kontenerze (dobrze), na laptopie szerszy podgląd.
- Komasowanie partii (popup) — formularz komasowania, na telefonie może być wąski modal.
- Eksport CSV i Trello — przyciski akcji, na telefonie warto stackować.
- Brak jasnych stanów pustych dla braku partii (do potwierdzenia w kodzie widoku).
- Ciemny motyw obsługiwany przez klasy `dark:` w formularzach i sekcjach.

## Możliwości poprawy UI/UX

### Telefon
- Lista partii jako karty na pełną szerokość z najważniejszymi danymi (numer, status, termin).
- Szczegóły partii: pola formularza jeden pod drugim, sekcje zwijane.
- Przyciski Trello i eksportu ≥ 44px, na pełną szerokość lub w zwartej grupie z zawijaniem.
- Kalendarz w lokalnie przewijanym kontenerze, naglepki dni czytelne.
- Modal komasowania na pełną szerokość ekranu z wewnętrznym przewijaniem.

### Laptop
- Lista partii w siatce lub pełnej tabeli z wieloma kolumnami.
- Szczegóły partii z polami obok siebie (siatka formularza).
- Kalendarz rozległy, bez konieczności przewijania poziomego przy standardowych oknach.
- Sekcja Trello z wyborem tablicy i list obok siebie.

## Requirements

### Requirement: Lista partii hodowlanych responsywna
Partie MUST być pokazywane jako czytelne karty na telefonie i jako siatka lub tabela na laptopie, bez poziomego przepełnienia całego widoku.

#### Scenario: Partie na telefonie
- **WHEN** użytkownik otwiera hodowlę matek na ekranie 375px
- **THEN** każda partia jest pokazana jako karta na pełną szerokość z numerem i statusem
- **AND** poziomy pasek przewijania strony nie pojawia się

#### Scenario: Partie na laptopie
- **WHEN** użytkownik otwiera hodowlę matek na ekranie 1280px
- **THEN** partie są pokazane w siatce wielokolumnowej lub pełnej tabeli

### Requirement: Akcje partii (Trello, eksport, komasowanie) wygodne w dotyku
Przyciski eksportu do Trello, wyboru tablicy/list i komasowania MUST mieć cel dotykowy co najmniej 44px na telefonie.

#### Scenario: Eksport do Trello na telefonie
- **WHEN** użytkownik dotyka przycisku eksportu partii do Trello na ekranie 375px
- **THEN** eksport jest iniciowany lub otwiera się komunikat o braku konfiguracji Trello
- **AND** przycisk ma co najmniej 44px wysokości

### Requirement: Kalendarz pracy czytelny na każdym ekranie
Harmonogram dni od przekładania larw MUST być dostępny w lokalnie przewijanym kontenerze na telefonie i w pełnej szerokości na laptopie.

#### Scenario: Kalendarz na telefonie
- **WHEN** użytkownik otwiera kalendarz pracy na ekranie 375px
- **THEN** dni harmonogramu są dostępne przez poziome przewijanie w obrębie kontenera, a nawigacja widoku pozostaje widoczna
