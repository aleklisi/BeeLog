# ui-ux-settings

## Purpose

Ustawienia i konto (`Settings`) — zwijane sekcje: profil publiczny, ogólne (konto, wygląd, język), pasieczyska towarowe (typy ramek), monitorowanie warrozy (globalny przełącznik), trutowiska (typy ulików, rasy, dni wygryzienia/unasiennienia, limit historii), hodowla matek (harmonogram serii, Trello), prywatność i zgody oraz usuwanie konta (modal).

## Stan obecny (analiza)

- Sekcje zwijane z ikonami i przełącznikami — dobrze na telefonie; na laptopie jedna wąska kolumna ustawień marnuje szerokość.
- Formularze modułów (typy ramek, typy ulików, rasy) — pola input + przycisk „Dodaj” w jednym wierszu, lista istniejących z przyciskami usuwania („❌” małe, `settings-icon-destructive-action`).
- Harmonogram hodowli (`settings-queen-rearing-schedule-timeline`) — kontener `min-width: 580px` z `overflow-x: auto` — na telefonie przewijanie poziome tylko w kontenerze (dobrze), etykiety dni pod kropkami.
- Sekcja Trello — siatka pól API Key, Token, board, listy — `repeat(auto-fit, minmax(...))` — responsywna, ale wąskie pola na bardzo wąskich ekranach.
- Modal usunięcia konta — `ui-modal-panel` z `max-height: 90vh`, na telefonie padding 0.625rem (istniejące media query).
- Przełącznik ciemnego motywu jako przycisk z gradientem — dobrze widoczny.
- Sekcja profilu publicznego — pola slug, nazwa, opis, adres, telefon, zdjęcie, podgląd, walidacja slugu, potwierdzenie zmiany slugu (alertdialog).

## Możliwości poprawy UI/UX

### Telefon
- Sekcje ustawień jedna pod drugą na pełnej szerokości.
- Pola formularzy (slug, nazwa, opis, adres, telefon) na pełnej szerokości.
- Przyciski usuwania typu zasobu („❌”) ≥ 44px lub z wyraźną strefą klikalną.
- Modal usunięcia konta na pełną szerokość z wewnętrznym przewijaniem.
- Harmonogram serii w przewijanym kontenerze, kropki dni wyraźne.

### Laptop
- Sekcje mogą być pokazywane z większą szerokością treści, formularze z polami obok siebie.
- Sekcja Trello z pełnymi polami obok siebie.
- Podgląd profilu publicznego obok formularza edycji.

## Requirements

### Requirement: Sekcje ustawień responsywne
Każda sekcja ustawień MUST na telefonie układać się w jednej kolumnie na pełnej szerokości, a na laptopie wykorzystywać szerokość ekranu z ograniczoną szerokością czytania formularzy.

#### Scenario: Ustawienia na telefonie
- **WHEN** użytkownik otwiera ustawienia na ekranie 375px
- **THEN** sekcje (profil publiczny, ogólne, pasieczyska, monitorowanie warrozy, trutowiska, hodowla, prywatność) są po sobie na pełnej szerokości 
- **AND** wszystkie sekcje są domyślnie zwinięte (widoczne tylko nagłówki)
- **AND** poziomy pasek przewijania nie pojawia się

#### Scenario: Ustawienia na laptopie
- **WHEN** użytkownik otwiera ustawienia na ekranie 1280px
- **THEN** formularze nie są niepotrzebnie rozciągnięte na całą szerokość ekranu

### Requirement: Przyciski usuwania zasobów wygodne w dotyku
Małe przyciski usuwania typu ramki, typu ułika i rasy („❌”) MUST mieć cel dotykowy co najmniej 44px na telefonie lub wyraźną otaczającą strefę klikalną.

#### Scenario: Usuwanie typu ramki na telefonie
- **WHEN** użytkownik dotyka przycisku usuwania typu ramki na ekranie 375px
- **THEN** typ ramki jest usuwany po potwierdzeniu
- **AND** cel dotykowy ma co najmniej 44px wysokości

### Requirement: Modal usunięcia konta na telefonie
Modal potwierdzenia usunięcia konta MUST mieścić się w wysokości i szerokości ekranu telefonu z dostępnymi przyciskami Anuluj/Usuń.

#### Scenario: Modal usunięcia konta na telefonie
- **WHEN** użytkownik otwiera modal usunięcia konta na ekranie 375px
- **THEN** modal mieści się w ekranie, pola i przyciski są dostępne, zawartość przewija się wewnątrz modala
