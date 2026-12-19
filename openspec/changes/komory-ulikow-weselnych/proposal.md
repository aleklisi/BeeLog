# Proposal: Komory ulików weselnych (1-4 komory A-D jako zakładki w jednym ulu)

## Why

Pojedynczy ulik weselny reprezentuje obecnie jedną komórę z jedną matką do unasiennienia. Hodowcy potrzebują możliwości prowadzenia wielu komór w jednym ulu weselnym (2, 3 lub 4 komory oznaczone A, B, C, D), gdzie każda komora ma niezależny stan — własną matkę, termin wygryzienia i unasiennienia — jak osobny ulik weselny, ale wyświetlane w widoku jednego ula jako zakładki. Liczba komór ma być konfigurowalna w Ustawieniach → Trutowiska.

## What Changes

- Dodanie nowego typu uliku weselnego z komorami: 1 (domyślnie) do 4 komór, oznaczonych A, B, C, D.
- Każda komora renderowana jako osobna zakładka w widoku detali ulika; przy jednej komorze etykieta „Komora A" bez paska zakładek, przy większej liczbie dodatkowe zakładki B, C itd.
- Każda komora ma niezależne stany (matka, stan, termin wygryzienia, unasiennienia, historia) jak osobny ulik weselny, ale w jednym widoku ula.
- Nowe ustawienie w Ustawieniach → Trutowiska: liczba komór uлика weselnego (1-4, domyślnie 1), dodając kolejny typ uliku.
- Widok listy ulików w trutowisku uwzględniający komory (podgląd komór lub wybór komory).

## Capabilities

### New Capabilities
- `komory-ulikow-weselnych`: Komory ulików weselnych — 1-4 niezależne komory (A-D) w jednym ulu weselnym jako zakładki, każda z własnym stanem i matką do unasiennienia; liczba komór konfigurowana w Ustawieniach → Trutowiska.

### Modified Capabilities
- (brak — nowe zachowanie, nie zmienia wymagań istniejących speców)

## Impact

- `frontend/src/Types/Ulik.elm`: struktura komór w uliku weselnym (komory A-D z niezależnymi stanami i matkami)
- `frontend/src/Types/Core.elm`: nowe ustawienie liczby komór, stan aktywnej komory w modelu
- `frontend/src/Views/UlikDetail.elm`: zakładki komór w widoku detali ulika
- `frontend/src/Views/Trutowisko.elm`: lista ulików z komorami w widoku trutowiska
- `frontend/src/Views/Modals.elm`: modal tworzenia/edycji ulika z wyborem liczby komór
- `frontend/src/Update/Ulik.elm`: logika stanów komór i przełączania zakładek
- `frontend/src/I18n/*`: nowe etykiety PL/EN (zakładki komór, ustawienie liczby komór)
- Brak nowych kolekcji, dokumentów, indeksów ani modyfikacji `firestore.rules`; zapis przez istniejące ścieżki
