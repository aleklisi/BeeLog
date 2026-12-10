# ui-ux-queen-availability

## Purpose

Dzienna dostępność matek linii hodowlanych (`QueenAvailability`) — tabela dostępności matek poszczególnych linii w dniach, filtry zakresu dat i linii hodowlanych, rozwijane wiersze z detalami oraz eksperymenty/exort danych (jeśli obecne w widoku).

## Stan obecny (analiza)

- Tabela dostępności z wierszami linii i kolumnami dni — gęste dane tabelaryczne, na telefonie bardzo wąskie komórki lub konieczność przewijania poziomego całego widoku.
- Filtry dat (od/do) i wybór linii — prawdopodobnie w jednym wierszu na górze, na wąskim ekranie mogą się ściskać.
- Rozwijane wiersze z detalami — na telefonie rozwinięcie wiersza może wyjść poza ekran lub zasłonić inne wiersze.
- Brak alternatywy kartowej dla tabeli na telefonie.
- Nagłówki tabeli z datami mogą być długie i nie mieścić się w wąskich komórkach.

## Możliwości poprawy UI/UX

### Telefon
- Tabela zastąpiona układem kartowym (jedna karta na linię z dniami jako wiersze wewnątrz) LUB tabela w lokalnie przewijanym kontenerze z widoczną nawigacją.
- Filtry dat i linii układane jeden pod drugim na pełnej szerokości.
- Rozwijane detale jako rozwinięcie karty na pełną szerokość, a nie wąski wiersz tabeli.
- Skrócone nagłówki dni (np. „Pn 1”) z pełnym datą w atrybucie title/tooltip.

### Laptop
- Pełna tabela z wieloma kolumnami dni, bez przewijania poziomego przy standardowej szerokości okna.
- Filtry w jednym wierszu obok siebie.
- Szerokie komórki z pełnymi datami i wartościami.

## Requirements

### Requirement: Dostępności matek w układzie przyjaznym dla telefonu
Dane tabelaryczne dostępności MUST na telefonie być pokazane jako karty pionowe albo w lokalnie przewijanym kontenerze, bez psucia układu reszty widoku.

#### Scenario: Dostępności na telefonie
- **WHEN** użytkownik otwiera dostępności matek na ekranie 375px
- **THEN** dane są czytelne jako karty pionowe lub w lokalnie przewijanym kontenerze
- **AND** poziomy pasek przewijania całej strony nie pojawia się; nawigacja i filtry pozostają widoczne

#### Scenario: Dostępności na laptopie
- **WHEN** użytkownik otwiera dostępności na ekranie 1280px
- **THEN** dane są pokazane jako pełna tabela z wieloma kolumnami dni

### Requirement: Filtry dat i linii dostępne na wąskim ekranie
Filtry zakresu dat i wyboru linii MUST układać się jeden pod drugim na pełnej szerokości na telefonie i mogą być w jednym wierszu na laptopie.

#### Scenario: Filtry na telefonie
- **WHEN** użytkownik otwiera filtr dat na ekranie 375px
- **THEN** pola „od” i „do” oraz selektor linii są w pełni widoczne i łatwe w dotknięciu
