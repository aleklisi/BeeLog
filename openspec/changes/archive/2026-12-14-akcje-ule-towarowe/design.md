# Design: Akcje w ulu towarowym

## Context

Zobacz `proposal.md` za motywacją i zakresem. Aplikacja BeeLog to PWA w Elm MVU z Firebase Auth i Cloud Firestore. Karta ula towarowego (`HiveDetail.elm`) już zawiera sekcję „Ustawienia” oraz zwijaną sekcję „Przegląd do oceny” (jeśli włączona). Notatki ula (`Note`) są obsługiwane przez istniejący port `jsSaveNote` i wyświetlane w sekcji „Notatki” karty ula. Nowa sekcja „Akcje” będzie renderowana w karcie ula towarowego niezależnie od innych sekcji.

## Goals / Non-Goals

**Goals:**

- Sekcja „Akcje” w karcie ula towarowego z pięcioma przyciskami: Odkład bez matki, Odkład z matką, Zsyaniec, Ścinanie mateczników, Miodobranie.
- Popup z pytaniem o liczbę ramek dla Odkład bez matki, Odkład z matką i Miodobranie (pole liczba całkowita ≥ 1, przyciski Zapisz/Anuluj).
- Zapis każdej akcji jako jednej nowej notatki w `hives/{hiveId}/notes` przez istniejący port `jsSaveNote`, z typem akcji, datą, autorem i – gdy dotyczy – liczbą ramek.
- Brak popupu dla Zsyaniec i Ścinanie mateczników (zapis bezpośredni).
- Dostępność wyłącznie dla uli towarowych i tylko dla zalogowanego właściciela pasieki.
- Bilingwalizm PL/EN, ciemny motyw, obsługa klawiatury, obszar aktywacji ≥ 44 px, focus.

**Non-Goals:**

- Nowa kolekcja ani dokumenty akcji poza istniejącymi notatkami ula.
- Wczytywanie poprzedniej akcji do edycji lub edycja istniejącej notatki z poziomu sekcji Akcje.
- Automatyczne obliczenia, scoring, wykresy ani rekomendacje na podstawie akcji.
- Uliki weselne – sekcja Akcje nie jest renderowana dla ulików.
- Offline drafts ani automatyczny zapis przed kliknięciem Zapisz.

## Decisions

### Data model

- Nowy typ Elm `HiveAction = OdkladBezMatki | OdkladZMatka | Zsyaniec | ScinanieMatecznikow | Miodobranie` w `Types/Core.elm`.
- Stan popupu w `Model`: `actionPopup : Maybe ( HiveAction, Int )` lub osobne pola (`showingActionPopup`, `pendingAction`, `frameCountInput`). Wypełniany tylko po otwarciu popupu dla akcji z ramkami.
- Notatka ula pozostaje bez zmian strukturalnie (`text`, `authorId`, `authorEmail`, `apiaryId`, `adminId`, `timestamp`). Tekst notatki zawiera typ akcji, datę, liczbę ramek (gdy dotyczy) i autora w czytelnym formacie.
- Nie ma nowych pól na dokumencie ula ani w `UserSettings`.

### Visibility and lifecycle

- Sekcja „Akcje” renderowana w karcie ula towarowego, obok sekcji „Ustawienia” (nie wewnątrz niej), widoczna tylko dla uli towarowych.
- Pięć przycisków akcji w układzie poziomym lub siatce, każdy z `data-testid` i etykietą PL/EN.
- Popup modalny (`role="dialog"`) z tytułem, polem liczby ramek, przyciskami Zapisz/Anuluj, zamknięciem Escape i powrotem fokusu do przycisku wywołującego.
- Stan popupu jest sesyjny i nie jest zapisywane w Firestore ani `localStorage`; nawigacja do innego ula zamyka popup.

### Saving

- Dla akcji z ramkami: po wpisaniu liczby ramek i kliknięciu Zapisz aplikacja formatuje treść notatki i tworzy jedną notatkę przez `jsSaveNote` z bieżącym użytkownikiem jako autorem. Popup zamyka się po sukcesie; formularz popupu nie jest czyszczony automatycznie poza zamknięciem.
- Dla akcji bez ramek: zapis bezpośredni po kliknięciu przycisku, bez popupu.
- Każdy zapis to nowa notatka; nie ma nadpisywania w miejscu.
- Błąd zapisu zachowuje otwarty popup i pokazuje komunikat.

### Note format

Każda notatka z akcją zaczyna się od znacznika, np. `[BeeLog akcja ula]`, a następnie używa stabilnych kluczy `[AKCJA]`, `[DATA]`, `[RAMEK]` (gdy dotyczy), `[AUTOR]`. Klucze są stałe niezależnie od języka; etykiety po kluczu są tłumaczone.

```text
[BeeLog akcja ula]
[AKCJA] Odkład bez matki
[DATA] 2026-06-10
[RAMEK] 5
[AUTOR] jan.kowalski@example.com
```

## Risks / Trade-offs

- **Notatka jest edytowalna, więc kontrakt formatu może zostać naruszony przez ręczne zmiany.** Mitigation: stały znacznik i stabilne klucze; parser ignoruje nieznane linie i emituje puste wartości dla brakujących kluczy.
- **Wielokrotne szybkie kliknięcia mogą tworzyć duplikaty notatek.** Mitigation: przycisk Zapisz wyłączany podczas trwania zapisu; każda akcja to osobna notatka, co jest zgodne z historią działań.
- **Brak walidacji liczby ramek może prowadzić do nieprawidłowych danych.** Mitigation: pole wymagane, liczba całkowita ≥ 1, komunikat błędu inline.

## Testing Strategy

- `make elm_test`: typy akcji, walidacja liczby ramek (≥ 1), format notatki i kluczy, otwieranie/zamykanie popupu, zapis notatki dla każdej z pięciu akcji.
- `make e2e_test`: sekcja Akcje widoczna tylko dla uli towarowych, popupy z pytaniem o ramki dla trzech akcji, brak popupu dla dwóch pozostałych, zapis notatki, ciemny motyw, obsługa klawiatury, Escape w popupie.
- `make rules_test`: potwierdzenie, że istniejące reguły właściciela pasieki仍然 zapobiegają nieautoryzowanym zapisom; brak nowych reguł.
- `make test_openspec`: ścisła walidacja tej zmiany.
