# Proposal: Zakładki zamiast zwijanych sekcji w widoku Zasobów hodowli matek

## Why

Widok **Zasoby hodowli matek** (`Views/QueenRearingResources.elm`) renderuje dziś cztery kolejne zwijane sekcje: „Matki reprodukcyjne”, „Startery”, „Finishery” i „Ramki hodowlane”. Aby zobaczyć listę lub formularz danego zasobu, użytkownik musi najpierw rozwinąć sekcję, a przy kilku otwartych sekcjach widok staje się długi i nieczytelny. Główny widok **Hodowla matek** korzysta już z paska zakładek („Lista serii”, „Kalendarz prac”, „Zestawienia”, „Dostępność matek”, „Eksport”), więc zamiana sekcji na zakładki ujednolici nawigację i da natychmiastowy dostęp do każdego typu zasobu.

## What Changes

- Zastąpić cztery zwijane sekcje czterema zakładkami w kolejności: **Matki reproduktorki** (domyślna), **Startery**, **Finishery**, **Ramki hodowlane**.
- Pasek zakładek ma wyglądać i zachowywać się jak pasek podwidoków w widoku **Hodowla matek** (`qr-view-switcher`): przyciski z wyróżnioną aktywną zakładką, obsługa trybu ciemnego, zawijanie na wąskich ekranach i czytelne cele dotykowe.
- Renderować wyłącznie treść aktywnej zakładki: formularz dodawania/edycji oraz listę danego typu zasobu. Usunąć nagłówki zwijania, chevrony i przełączanie przez `ToggleSettingsSection` z tego widoku.
- Zachować dotychczasowe funkcje bez zmian: dodawanie, edycja, usuwanie, otwieranie szczegółów zasobu, kalendarz zajętości, link NFC ramki, walidację formularzy, liczniki pozycji, puste stany i tłumaczenia PL/EN.
- Stan aktywnej zakładki trzymać wyłącznie w modelu sesji (jak `queenRearingSubView`); przełączanie zakładek nie zapisuje niczego do Firestore ani `localStorage`. Po wejściu w szczegóły zasobu i powrocie aktywna pozostaje ta sama zakładka; ponowne uruchomienie aplikacji wraca do „Matki reproduktorki”.
- Nie zmieniać modelu danych, kolekcji, indeksów, reguł Firestore ani portów.

## Capabilities

### New Capabilities

- Brak nowych capability; zmiana modyfikuje istniejącą specyfikację.

### Modified Capabilities

- `queen-rearing-resources`: widok **Zarządzanie zasobami** składa się z czterech zakładek zamiast trzech/czterech zwijanych sekcji; wymagania dotyczące list i formularzy odwołują się do zakładek zamiast rozwiniętych sekcji.

## Impact

- `frontend/src/Views/QueenRearingResources.elm` — pasek zakładek, warunkowe renderowanie treści, usunięcie `sectionCard`/`ToggleSettingsSection`.
- `frontend/src/Types/Core.elm` — nowy typ zakładki zasobów, pole modelu i wiadomość `SetQueenRearingResourcesTab`.
- `frontend/src/Main.elm` — inicjalizacja domyślnej zakładki.
- `frontend/src/Update/QueenRearing.elm` — obsługa przełączania zakładki (bez zapisu i bez portów).
- `frontend/src/I18n/*` — etykiety zakładek PL/EN (jeśli nie są już dostępne w tłumaczeniach widoku).
- Testy: `frontend/tests/QueenRearingTest.elm` (lub nowy test widoku) oraz `e2e/views/queen-rearing/resources.spec.js` i `e2e/views/queen-rearing/export.spec.js` — zamiana kliknięć `qr-resource-toggle-*` na zakładki `qr-resources-tab-*`.
- Bez zmian w Firestore, regułach, indeksach i portach JS.

## Decisions

1. **Zestaw zakładek (Grill me, 2026-12-16):** cztery osobne zakładki — „Matki reproduktorki”, „Startery”, „Finishery”, „Ramki hodowlane”; domyślnie aktywna „Matki reproduktorki”. Odrzucono scalanie starterów i finisherów, aby zachować dotychczasowy podział typów zasobów i nie mieszać ich list.
2. **Wzorzec wizualny:** pasek zakładek i style przycisków jak w widoku **Hodowla matek** (`qr-view-switcher` + `qr-custom-btn`), z aktywną zakładką w kolorze akcentu i wariantami dla trybu ciemnego.
3. **Zakres treści:** zakładka zawiera wyłącznie formularz i listę swojego typu zasobu; usuwamy zwijane nagłówki, chevrony i licznik z nagłówka, a licznik pozycji pokazujemy w etykiecie zakładki.
4. **Stan sesyjny:** aktywna zakładka w modelu, bez zapisu do Firestore/`localStorage`; powrót ze szczegółów zasobu zachowuje zakładkę, restart aplikacji resetuje do pierwszej.
5. **Bez zmian danych i uprawnień:** brak nowych pól dokumentów, kolekcji, indeksów, reguł i portów; istniejące ścieżki zapisu i usuwania zasobów pozostają bez zmian.

## Notes

Przegląd Grill me jest zapisany w `notes_and_questions.md`; decyzja o zestawie zakładek została potwierdzona przez użytkownika, a pozostałe obszary rozstrzygnięto na podstawie kodu. Szczegóły techniczne i strategia testów znajdują się w `design.md`.
