# ui-ux-hive-detail

## Purpose

Karta ula towarowego (`HiveDetail`) — dane techniczne ula (nazwa, typ, ramki, nadstawki), matka i opalitek, link NFC, poławiacz pyłku, edytor korpusów (dla uli korpusowych), konfiguracja gniazda i nadstawek (dla leżaka/kombinowanego) oraz notatki z dyktowaniem głosowym i zdjęciem stanu ula.

## Stan obecny (analiza)

- Sekcje zwijane (Ustawienia, Matka Pszczela) — dobrze na telefonie, na laptopie sekcja ustawień rozciąga się na pełną szerokość przy długich polach select/input.
- Wszystkie inputy i selecty mają inline `style "width" "100%"` — na laptopie formularze zbyt szerokie, trudne w czytaniu długich linii.
- Edytor korpusów: przyciski dodania korpusu nad/pod („+ ⬆️”, „+ ⬇️”) i usuwania („🗑️”) to małe przyciski `min-h-9` (36px) — poniżej celu dotykowego 44px na telefonie.
- Strefy przeciągania korpusów (przed/po) są wąskie (24px wysokie) — na telefonie trudne w trafieniu, na laptopie niewidoczne bez instrukcji.
- Notatki: textarea, przyciski Dyktuj/Zapisz/Zrzut uła w jednym wierszu — na wąskim ekranie mogą się zawijać nieestetycznie.
- Link NFC: pole readonly + przycisk Kopiuj — działa, ale pole ma `min-width: 200px`, co na bardzo wąskich ekranach może się nie mieścić.
- Brak etykiet opisowych dla skrótów klawiszowych reorder korpusów (istnieją w kodzie, niewidoczne w UI).

## Możliwości poprawy UI/UX

### Telefon
- Pola formularza na pełną szerokość, sekcje ustawień jednokolumnowe.
- Przyciski akcji korpusów (dodaj nad/pod, usuń) w jednym wierszu z każdym mindestens 44px, lub w dwie stacked grupy na bardzo wąskich ekranach.
- Strefy drop korpusów wyraźnie zaznaczone, min. 44px wysokości.
- Przyciski notatek (Dyktuj, Zapisz, Zrzut uła) układane w jeden wiersz z zawijaniem lub w dwie kolumny na wąskich ekranach.
- Pole NFC bez sztywnego `min-width: 200px`.

### Laptop
- Sekcje ustawień mogą układać się obok siebie (dwa wąskie formularze side by side) z ograniczoną szerokością czytania.
- Edytor korpusów z wyraźnymi strefami drop i wystarczającą szerokością podglądu pionowego ula.

## Requirements

### Requirement: Formularz danych technicznych czytelny na każdym ekranie
Pola nazwy, typu ula, ramki i nadstawki MUST być łatwe w obsłudze na telefonie i nie być niepotrzebnie rozciągnięte na laptopie.

#### Scenario: Pola na telefonie
- **WHEN** użytkownik edytuje dane techniczne uła na ekranie 375px
- **THEN** każde pole input/select zajmuje pełną szerokość sekcji i mieści się w ekranie
- **AND** etykiety pól są w pełni czytelne

#### Scenario: Pola na laptopie
- **WHEN** użytkownik edytuje dane techniczne uła na ekranie 1280px
- **THEN** powiązane pola mogą być grupowane obok siebie z ograniczoną szerokością czytania
- **AND** żadne pole nie wychodzi poza obszar treści

### Requirement: Przyciski edytora korpusów wygodne w dotyku
Przyciski dodania korpusu nad, dodania korpusu pod i usunięcia korpusu MUST mieć cel dotykowy co najmniej 44px wysokości na telefonie.

#### Scenario: Dodanie korpusu nad na telefonie
- **WHEN** użytkownik dotyka przycisku „Dodaj korpus nad” na ekranie 375px
- **THEN** nowy korpus zostaje dodany nad wybranym korpusem
- **AND** przycisk ma co najmniej 44px wysokości i jest odróżnialny od przycisku usunięcia

### Requirement: Notatki i dyktowanie dostępne na każdym ekranie
Obszar notatki i przyciski dyktowania, zapisu i zdjęcia stanu uła MUST być dostępny i czytelny na telefonie i laptopie.

#### Scenario: Zapis notatki na telefonie
- **WHEN** użytkownik wpisuje notatkę i dotyka przycisku „Zapisz Notatkę” na ekranie 375px
- **THEN** notatka jest zapisywana i pojawia się na liście notatek
- **AND** przyciski Dyktuj, Zapisz i Zrzut uła nie nachodzą na siebie
