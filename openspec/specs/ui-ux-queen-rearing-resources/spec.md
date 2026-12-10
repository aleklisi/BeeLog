# ui-ux-queen-rearing-resources

## Purpose

Zasoby hodowlane (`QueenRearingResources`) — zarządzanie matkami hodowlanymi i ramkami hodowlanymi: listy zasobów, formularze dodawania/edycji (nazwa, rasa, linia, opalitek, liczba larw, tag NFC) oraz przypisywanie zasobów do partii.

## Stan obecny (analiza)

- Widok zasobów jest jedną z gęstszych sekcji hodowli: formularze zasobów z wieloma polami (nazwa, typ, rasa, linia, opalitek, kolor, numer, liczba larw, tag NFC).
- Pola formularza mają inline `width: 100%` — dobrze na telefonie, na laptopie zbyt szerokie i trudne w czytaniu.
- Brak widocznej siatki/resource overview na pierwszy rzut oka — zasoby prawdopodobnie jako lista, która na laptopie marnuje szerokość.
- Przyciski akcji zasobów (zapisz, anuluj, usuń) — mały cel dotykowy możliwy przy kompaktowych przyciskach.
- Puste stany dla braku zasobów — do weryfikacji w UI.

## Możliwości poprawy UI/UX

### Telefon
- Każdy zasób jako karta na pełną szerokość z kluczowymi danymi (nazwa, typ, rasa, opalitek).
- Formularz dodawania/edycji pola jeden pod drugim na pełnej szerokości.
- Przyciski zapisu/anulowania ≥ 44px, wyraźnie odróżnialne (primary zielony, anulowanie neutralne).

### Laptop
- Zasoby w siatce wielokolumnowej kart lub w tabeli.
- Formularz z polami obok siebie (np. nazwa i typ w jednym wierszu) z ograniczoną szerokością.

## Requirements

### Requirement: Karty zasobów hodowlanych czytelne na każdym ekranie
Zasoby (matki hodowlane, ramki hodowlane) MUST być pokazywane jako karty na telefonie i w siatce/tabeli na laptopie, bez převyšania szerokości ekranu.

#### Scenario: Zasoby na telefonie
- **WHEN** użytkownik otwiera zasoby hodowlane na ekranie 375px
- **THEN** każdy zasób jest pokazany jako karta na pełną szerokość z najważniejszymi danymi
- **AND** poziomy pasek przewijania nie pojawia się

#### Scenario: Zasoby na laptopie
- **WHEN** użytkownik otwiera zasoby hodowlane na ekranie 1280px
- **THEN** zasoby są pokazane w siatce wielokolumnowej lub tabeli

### Requirement: Formularz zasobu wygodny w dotyku
Pola formularza zasobu (nazwa, rasa, linia, opalitek, numer, tag NFC, liczba larw) MUST mieścić się na wąskim ekranie i mieć wyraźne etykiety.

#### Scenario: Dodawanie zasobu na telefonie
- **WHEN** użytkownik wypełnia formularz nowego zasobu na ekranie 375px
- **THEN** wszystkie pola są dostępne jeden pod drugim na pełnej szerokości
- **AND** przyciski Zapisz i Anuluj mają co najmniej 44px wysokości
