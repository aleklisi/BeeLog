# ui-ux-todo-view

## Purpose

Widok zadań do zrobienia (`Todo`) — automatycznie generowana lista pilnych zadań i problemów dla uli towarowych, ulików weselnych i serii hodowlanych, z grupami nasilenia (krytyczne/ostrzeżenia/informacje), licznikiem pilnych zadań w menu, nawigacją powrotną do obiektu i paskiem podsumowania.

## Stan obecny (analiza)

- Grupy zadań jako sekcje z kartami zadań — karta ma `tabindex 0`, `role="button"`, obsługuje Enter/Spatę (dobrze dla accessibility), lewy border nasilenia, ikona nasilenia i etykieta.
- Nagłówek z powrotem i tytułem — na wąskim ekranie dobrze.
- Pasek podsumowania (pilne zadania) na dole — `flex space-between` z `flex-wrap`, na wąskim ekranie tekst może się zawijać obok siebie — OK, ale warto sprawdzić.
- Cap notice (limit 200) — pasek ostrzegawczy, czytelny.
- Stany pusty i ładowanie obecne i czytelne.
- Karty zadań w jednej kolumnie z `gap-16px` — na laptopie jedna wąska kolumna marnuje miejsce.
- Akcja zadania (`compactButton Primary` wewnątrz karty) — mały przycisk, może być trudny w trafieniu palcem.

## Możliwości poprawy UI/UX

### Telefon
- Karty zadań na pełną szerokość, jedna kolumna, min. 44px dla całej karty jako celu dotykowego.
- Przycisk akcji zadania wyraźny, ≥ 44px lub jako strefa całej karty.
- Termin i nasilenie w jednym wierszu z zawijaniem.
- Pasek podsumowania z zawijaniem tekstu na wąskich ekranach.

### Laptop
- Karty zadań w siatce wielokolumnowej (2–3 kolumny).
- Pełny pasek podsumowania w jednym wierszu.

## Requirements

### Requirement: Karty zadań wygodne w dotyku i dostępne z klawiatury
Karta zadania MUST mieć cel dotykowy co najmniej 44px na telefonie i obsługiwać Enter oraz Spację (już zaimplementowane), z wyraźnym stanem fokusu.

#### Scenario: Otwarcie zadania z karty na telefonie
- **WHEN** użytkownik dotyka karty zadania na ekranie 375px
- **THEN** aplikacja nawiguje do obiektu docelowego (ul, ulik, partia lub pasieka)
- **AND** karta ma co najmniej 44px wysokości i wyraźny stan fokusu

#### Scenario: Aktywacja z klawiatury
- **WHEN** użytkownik focusuje kartę zadania i naciska Enter lub Spację
- **THEN** zadanie jest aktywowane (nawigacja do obiektu)

### Requirement: Układ zadań responsywny
Zadania MUST układać się w jednej kolumnie na telefonie i w siatce wielokolumnowej na laptopie, bez nakładania się terminów i etykiet nasilenia.

#### Scenario: Zadania na telefonie
- **WHEN** użytkownik otwiera widok zadań na ekranie 375px
- **THEN** każde zadanie jest kartą na pełną szerokość z tytułem, opisem, nasileniem i terminem
- **AND** żaden element nie wychodzi poza ekran

#### Scenario: Zadania na laptopie
- **WHEN** użytkownik otwiera widok zadań na ekranie 1280px
- **THEN** zadania układają się w siatkę wielokolumnową

### Requirement: Pasek podsumowania czytelny na wąskim ekranie
Pasek z liczbą pilnych zadań MUST na telefonie zawijać tekst zamiast go przycinać.

#### Scenario: Pasek podsumowania na telefonie
- **WHEN** użytkownik otwiera widok zadań na ekranie 375px z pilnymi zadaniami
- **THEN** pasek podsumowania jest w pełni widoczny i tekst się zawija

### Requirement: Wpisy informacyjne z tagu TODO
Wpisy wygenerowane z notatek uli towarowych oznaczonych tagiem `todo` MUST być prezentowane w grupie informacji, NIE mogą zwiększać licznika pilnych zadań w menu i MUSZĄ otwierać kartę ula po aktywacji.

#### Scenario: Wpis TODO w grupie informacji
- **WHEN** użytkownik otwiera widok zadań, a ul ma notatkę z tagiem `todo`
- **THEN** wpis jest widoczny w grupie informacji z etykietą akcji „Otwórz ul”
- **AND** licznik pilnych zadań w menu nie uwzględnia tego wpisu

#### Scenario: Nawigacja z wpisu TODO
- **WHEN** użytkownik aktywuje wpis TODO
- **THEN** aplikacja otwiera kartę ula zawierającą tę notatkę
