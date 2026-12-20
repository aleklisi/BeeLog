# Proposal: Komory ulików weselnych (1-4 komory A-D jako zakładki w jednym ulu)

## Why

Pojedynczy ulik weselny reprezentuje obecnie jedną komórę z jedną matką do unasiennienia. Hodowcy potrzebują możliwości prowadzenia wielu komór w jednym ulu weselnym (2, 3 lub 4 komory oznaczone A, B, C, D), gdzie każda komora ma niezależny stan — własną matkę, termin wygryzienia i unasiennienia — jak osobny ulik weselny, ale wyświetlane w widoku jednego ula jako zakładki. Liczba komór ma być konfigurowalna w Ustawieniach → Trutowiska.

## What Changes

- Dodanie nowego typu uliku weselnego z komorami: 1 (domyślnie) do 4 komór, oznaczonych A, B, C, D.
- Każda komora renderowana jako osobna zakładka w widoku detali ulika; przy jednej komorze etykieta „Komora A" bez paska zakładek, przy większej liczbie dodatkowe zakładki B, C itd.
- Każda komora ma niezależne stany (matka, stan, termin wygryzienia, unasiennienia, historia) jak osobny ulik weselny, ale w jednym widoku ula.
- Nowe ustawienie w Ustawieniach → Trutowiska: liczba komór uлика weselnego (1-4, domyślnie 1), dodając kolejny typ uliku.
- Widok listy ulików w trutowisku uwzględniający komory (podgląd komór lub wybór komory).

## Decisions

1. **Liczba komór (1–4, domyślnie 1):** każdy typ uliku w Ustawieniach → Trutowiska ma własną liczbę komór (1–4), a każdy ulik dziedziczy ją przy tworzeniu i edycji; nie ma osobnego globalnego ustawienia.
2. **Jedna komora:** „Komora A" bez paska zakładek; przy 2–4 komorach zakładki A–D w widoku detali.
3. **Niezależne stany:** każda komora ma własny stan, matkę, terminy wygryzienia/unasiennienia i historię; przełączanie zakładek w detalu jest stanem sesyjnym bez zapisu.
4. **Model danych:** komory jako lista `chambers` w dokumencie ulika (`List Chamber`), z domyślną komorą „Komora A"; bez nowych kolekcji, dokumentów, indeksów ani modyfikacji `firestore.rules`; zapis przez istniejące ścieżki.
5. **Zgodność wsteczna:** dokument bez `chambers` uzyskuje `chambersCount = length chambers`; brak obu pól pozostawia ich brak (nie tworzymy domyślnej komory).
6. **Lista i ustawienia:** lista ulików w trutowisku oraz wiersz ustawień ulika renderują wszystkie komory inline z etykietami i niezależnym stanem/osią czasu; jedna komora — kompaktowy widok.
7. **Migracja i legacy:** `jsLoadUserSettings` normalizuje stary format ustawień; `UlikType` ma pole `chambers`; usunięto globalne `defaultUlikChambers`.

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
