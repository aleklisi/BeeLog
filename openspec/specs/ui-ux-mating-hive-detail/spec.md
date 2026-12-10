# ui-ux-mating-hive-detail

## Purpose

Karta uлика weselnego (`UlikDetail`) — oś czasu cyklu matki (wygryzienie, unasiennienie, termin 30 dni, podłożenie matki, dziś), ustawienia (nazwa, typ, daty, rasa i linia matki, opalitek), link NFC, podsumowanie operacyjne, przyciski przejść stanów (B/M/N/UNC/P) oraz historia zmian ułika.

## Stan obecny (analiza)

- Oś czasu jako pasek absolutnie pozycjonowany w karcie — na bardzo wąskich ekranach etykiety pod paskiem (10px) są małe, ale mieszczą się dzięki zawijaniu `flex-wrap`.
- Przyciski przejść stanów układane w jednej kolumnie z `gap-8px` — dobrze na telefonie, na laptopie wąska kolumna przyduża.
- Przyciski stanowe (`MatingState`) mają min. 48px (`state-transition-buttons > button`) — spełniają cel 44px.
- Pole daty podłożenia matki z przyciskiem „Ustaw na dzisiaj” i „Wyczyść” w jednym wierszu — na telefonie `flex-wrap` pomaga, ale przyciski mogą być ciasne.
- Sekcja ustawienia zwijana — dobrze na telefonie.
- Podsumowanie operacyjne jako zwykły tekst z `<br>` — na telefonie może być długą linią, wartość czytelna.
- Brak widocznej informacji, które przyciski stanowe są dostępne w zależności od stanu (są warunkowo renderowane — OK).
- Brak stanu pustego dla braku danych ułika — obsłużone przez komunikat ładowania.

## Możliwości poprawy UI/UX

### Telefon
- Oś czasu na pełną szerokość karty, etykiety dat 10px czytelne, znacznik „teraz” wyraźny.
- Przyciski przejść stanów na pełną szerokość lub w dwie kolumny na szerokich telefonach.
- Pola dat z przyciskami obok siebie z zawijaniem.
- Podsumowanie operacyjne jako lista lub zwinięte karty.

### Laptop
- Oś czasu szersza, sekcja ustawień z ograniczonym marginesem czytania, przyciski stanowe w jednym lub dwóch wierszach z etykietami.

## Requirements

### Requirement: Przyciski przejść stanów ułika wygodne w dotyku
Wszystkie przyciski zmiany stanu ułika (B, M, N, UNC, P, zaopalitkuj, opróżnij) MUST mieć cel dotykowy co najmniej 44px na telefonie i wyraźne etykiety.

#### Scenario: Przejście stanu na telefonie
- **WHEN** użytkownik dotyka przycisku „Matka się wygryzła (N)” na ekranie 375px
- **THEN** stan ułika zmienia się na N i zmiana jest zapisywana
- **AND** przycisk ma co najmniej 44px wysokości

#### Scenario: Odróżnialność akcji destrukcyjnych
- **WHEN** użytkownik widzi przyciski „Opróżnij ulik (P)” i „Matka strutowiała (B)” na telefonie
- **THEN** oba przyciski mają styl destructive (czerwony) odróżnialny od akcji neutralnych i primary

### Requirement: Oś czasu cyklu matki czytelna na telefonie i laptopie
Oś czasu z wszystkimi terminami MUST mieścić się w karcie na wąskim ekranie i wykorzystywać szerszy pasek na laptopie.

#### Scenario: Oś czasu na ekranie 375px
- **WHEN** użytkownik otwiera kartę ułika z ustawioną datą wygryzienia na ekranie 375px
- **THEN** pasek osi czasu mieści się w szerokości karty
- **AND** znacznik „teraz” oraz kolorowe odcinki (do wygryzienia, do unasiennienia, po 30 dniach) są widoczne

### Requirement: Formularz ustawień ułika dostępny na każdym ekranie
Pola nazwy, typu, dat, rasy, opalitka i numeru MUST być łatwe w uzupełnieniu na telefonie i nie rozciągać się niepotrzebnie na laptopie.

#### Scenario: Uzupełnienie daty na telefonie
- **WHEN** użytkownik wybiera datę podłożenia matki na ekranie 375px
- **THEN** pole daty i przyciski „Ustaw na dzisiaj” / „Wyczyść” mieszczą się w ekranie
- **AND** walidacja daty (błąd przyszłej daty itp.) jest wyświetlana pod polem
