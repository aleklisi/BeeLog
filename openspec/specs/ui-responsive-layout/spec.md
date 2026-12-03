# ui-responsive-layout Specification

## Purpose
Definiuje wymagania dotyczące responsywnego układu widoków BeeLog, tak aby każdy obecny i kolejny widok działał i wyglądał czytelnie zarówno na telefonie, jak i na laptopie czy komputerze stacjonarnym — bez utrzymywania osobnych wersji widoków.

## Requirements

### Requirement: Brak poziomego przepełnienia na ekranach mobilnych
Każdy widok aplikacji MUST mieścić się w szerokości ekranu telefonu (od 360px szerokości) bez wymuszania poziomego przewijania całej strony.

#### Scenario: Otwarcie widoku na wąskim ekranie telefonu
- **WHEN** użytkownik otwiera dowolny główny widok lub formularz na urządzeniu o szerokości 360px–430px
- **THEN** cała zawartość strony mieści się w szerokości viewportu, a poziomy pasek przewijania strony nie pojawia się

#### Scenario: Długie teksty, nazwy i identyfikatory
- **WHEN** element widoku wyświetla długą nazwę pasieki, ula, etykietę lub adres e-mail na ekranie mobilnym
- **THEN** tekst zawija się lub jest kontrolowanie skracany bez rozpychania układu poza szerokość ekranu

### Requirement: Układ jednokolumnowy i elastyczne nagłówki na mobile
Wielokolumnowe siatki, paski narzędzi, nagłówki z przyciskami oraz filtry MUST na wąskich ekranach przechodzić w układ jednokolumnowy lub zawijać się w czytelne wiersze bez nakładania się elementów.

#### Scenario: Nagłówek widoku z wieloma akcjami na telefonie
- **WHEN** nagłówek widoku zawiera tytuł oraz przyciski akcji na wąskim ekranie
- **THEN** przyciski układają się poniżej tytułu lub zawijają do kolejnego wiersza, zachowując pełną czytelność etykiet

#### Scenario: Formularze z wieloma polami obok siebie
- **WHEN** formularz używa układu wielokolumnowego na szerszych ekranach
- **THEN** na ekranie telefonu pola układają się jedno pod drugim z pełną szerokością dostępną dla użytkownika

### Requirement: Wykorzystanie przestrzeni na laptopach i komputerach
Na ekranach średnich i dużych (od 768px wzwyż) widoki MUST wykorzystywać dostępną szerokość w sposób ergonomiczny dla pracy myszą i klawiaturą — bez pozostawiania wąskiej, mobilnej kolumny na dużym ekranie ani nadmiernego rozciągania formularzy.

#### Scenario: Przeglądanie list i siatek na laptopie
- **WHEN** użytkownik otwiera widok z wieloma elementami (np. pasieki, ule, zasoby wychowu matek) na ekranie o szerokości co najmniej 768px
- **THEN** elementy układają się w czytelną siatkę wielokolumnową lub pełną tabelę, a główne akcje nagłówka pozostają wyrównane poziomo obok tytułu

#### Scenario: Czytelna szerokość formularzy i treści tekstowych na dużym ekranie
- **WHEN** użytkownik wypełnia formularz lub przegląda ustawienia na monitorze komputera
- **THEN** główny obszar roboczy zachowuje ograniczoną, wygodną szerokość czytania, a powiązane pola formularza mogą być grupowane obok siebie

### Requirement: Wygodna obsługa dotykowa na telefonie
Wszystkie interaktywne elementy widoków (przyciski, przełączniki, kafelki uli, pozycje menu, pola formularzy) MUST mieć rozmiar i odstępy umożliwiające pewne trafienie palcem bez przypadkowego uruchomienia sąsiedniej akcji.

#### Scenario: Aktywacja elementów w gęstej liście lub siatce
- **WHEN** użytkownik korzysta z listy uli, pasiek lub akcji na ekranie dotykowym
- **THEN** każdy element interaktywny zachowuje minimalną wysokość celu dotykowego (co najmniej 44px) oraz wyraźny odstęp od sąsiednich elementów

#### Scenario: Wypełnianie pól tekstowych na telefonie
- **WHEN** użytkownik ustawia fokus na polu tekstowym lub selektorze w formularzu na telefonie
- **THEN** pole jest dobrze widoczne, mieści się na ekranie wraz z etykietą, a tekst pozostaje czytelny bez konieczności ręcznego powiększania widoku

### Requirement: Czytelna prezentacja gęstych danych i tabel
Widoki zawierające tabele, harmonogramy lub wielokolumnowe zestawienia MUST na ekranach mobilnych prezentować dane w układzie kartowym albo w wydzielonym kontenerze z lokalnym przewijaniem poziomym, bez psucia układu reszty widoku.

#### Scenario: Tabela lub harmonogram na wąskim ekranie
- **WHEN** widok wyświetla dane tabelaryczne lub oś czasu szerszą niż ekran telefonu
- **THEN** dane są pokazane jako czytelne karty pionowe albo wewnątrz lokalnie przewijanego kontenera, podczas gdy nawigacja i główne akcje widoku pozostają w pełni widoczne w szerokości ekranu

### Requirement: Modale, okna potwierdzenia i menu dopasowane do ekranu telefonu
Okna modalne, menu główne oraz panele wysuwane MUST mieścić się w granicach szerokości i wysokości ekranu telefonu i umożliwiać łatwe zamknięcie lub zatwierdzenie akcji.

#### Scenario: Otwarcie modala lub menu na niskim ekranie telefonu
- **WHEN** użytkownik otwiera menu główne lub okno dialogowe z dłuższą treścią na telefonie
- **THEN** zawartość okna przewija się wewnętrznie w granicach ekranu, a przyciski zamknięcia i głównego działania pozostają dostępne

### Requirement: Weryfikacja mobilna i desktopowa dla kolejnych widoków
Każdy nowo dodawany widok lub istotna zmiana układu MUST posiadać automatyczną weryfikację renderowania zarówno na mobilnym (np. 375x812), jak i desktopowym (np. 1280x800) rozmiarze viewportu, sprawdzającą brak poziomego przepełnienia, brak nakładania się elementów i dostępność głównych akcji.

#### Scenario: Dodanie nowego widoku do aplikacji
- **WHEN** wdrażany jest nowy widok lub moduł UI
- **THEN** testy E2E weryfikują główny przepływ oraz brak błędów układu zarówno w viewporcie telefonu, jak i laptopa
