# Proposal: Integracja z Trello dla Hodowli Matek Pszczelich (Darmowe funkcje Trello)

## Why

Hodowla matek pszczelich wymaga ścisłego przestrzegania harmonogramu. Pszczelarze często korzystają z darmowego planu Trello do organizacji zadań. Integracja BeeLog z Trello powinna w 100% opierać się wyłącznie na **darmowych funkcjach Trello** (bez płatnych Power-Ups, takich jak Custom Fields), wykorzystując standardowe karty, listy, etykiety, opisy, terminy (Due Dates) oraz checklisty.

## What Changes

- Dodać możliwość konfiguracji klucza API i tokena Trello oraz wyboru darmowej tablicy i listy.
- Automatyczne tworzenie lub eksport darmowej karty Trello dla serii hodowlanej zawierającej:
  - **Nazwę karty**: Numer serii oraz matkę reproduktorkę (np. `Seria #12 - Matka: Krainka Karpatka 104`).
  - **Opis karty**: Wszystkie szczegóły szczepienia, liczba larw, starter, finisher, nr listwy w cieplarce oraz pełne podsumowanie w czytelnym formacie tekstowym (zastępując płatne pola niestandardowe).
  - **Listę zadań (Checklist)** z datami na kolejne kroki (np. `[11/12/2027] - Przełóż do z finishera 12 do cieplarki`).
  - **Etykiety (Labels)** (dostępne w darmowym planie):
    - Matka reproduktorka
    - Starter
    - Finisher
    - Nr listwy w cieplarce
  - **Termin karty (Due Date)**: Dzień wygryzienia serii.
- **Dodatkowe darmowe możliwości**:
  - **Przenoszenie karty między listami przez API**: Automatyczna zmiana listy karty w Trello (np. z *Starter* na *Finisher*) w momencie zmiany etapu w BeeLog (w pełni darmowe operacje API).
  - **Powiadomienia e-mail / push z Trello**: Standardowe darmowe przypomnienia Trello o zbliżających się terminach kart.

## Capabilities

### New Capabilities
- `queen-rearing-trello`: integracja z darmowym Trello (karty, etykiety, terminy, checklisty).

### Modified Capabilities
- `queen-rearing`: dodanie opcji eksportu serii do Trello.

## Impact

- Nowe ustawienia integracji w aplikacji.
- Komunikacja z darmowym REST API Trello.
- Brak jakichkolwiek kosztów po stronie Trello (brak wymogu planów Standard/Premium).
