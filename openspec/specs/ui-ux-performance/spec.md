# ui-ux-performance

## Purpose

Analiza wydajności (`Performance`) — porównanie pasieczysk weselnych i serii hodowlanych z filtrami okresu, częściowymi metrykami z notatek oraz eksportem do CSV. Widok analityczny z gęstymi danymi.

## Stan obecny (analiza)

- Filtry: okres (last90 itd.), pasieczysko, zakładka wydajności (apiaries/series) — na górze widoku, na wąskim ekranie mogą zajmować dużo miejsca pionowo.
- Metryki i wykresy/tabele porównawcze — gęste zestawienia, na telefonie trudne do odczytania w wąskich komórkach.
- Eksport CSV — przycisk akcji, na telefonie warto expressive.
- Brak stanów pustych dla braku danych w wybranym okresie (do weryfikacji).

## Możliwości poprawy UI/UX

### Telefon
- Filtry jako zwijana sekcja lub pola jeden pod drugim na pełnej szerokości.
- Metryki jako karty jednowierszowe (np. „miod: X kg”, „ule: Y”) zamiast szerokiej tabeli.
- Tabele porównawcze jako karty lub lokalnie przewijany kontener.
- Przycisk eksportu CSV ≥ 44px, wyraźny.

### Laptop
- Filtry w jednym wierszu obok siebie.
- Pełne tabele i wykłady porównawcze z wieloma kolumnami.
- Szeroki obszar roboczy na wykresy.

## Requirements

### Requirement: Metryki wydajności czytelne na telefonie
Częściowe metryki notatek i porównania MUST na telefonie być pokazane jako czytelne karty, a nie nieczytelne wąskie komórki tabeli.

#### Scenario: Metryki na telefonie
- **WHEN** użytkownik otwiera analizę wydajności na ekranie 375px
- **THEN** kluczowe metryki są pokazane jako karty na pełną szerokość
- **AND** poziomy pasek przewijania strony nie pojawia się

#### Scenario: Metryki na laptopie
- **WHEN** użytkownik otwiera analizę wydajności na ekranie 1280px
- **THEN** metryki są pokazane w pełnej tabeli/wykładzie porównawczym

### Requirement: Eksport CSV dostępny na każdym ekranie
Przycisk eksportu wyników do CSV MUST być łatwy w dotknięciu na telefonie i kliknięciu na laptopie.

#### Scenario: Eksport na telefonie
- **WHEN** użytkownik dotyka przycisku eksportu CSV na ekranie 375px
- **THEN** plik CSV jest pobierany lub pojawia się komunikat o braku danych
- **AND** przycisk ma co najmniej 44px wysokości
