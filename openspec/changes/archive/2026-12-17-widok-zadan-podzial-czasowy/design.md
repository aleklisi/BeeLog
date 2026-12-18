# Design

## Context

Zobacz `proposal.md` za motywacją oraz `specs/widok-zadan-podzial-czasowy/spec.md` za wymaganiami i scenariuszami testowymi. Istniejący widok zadań (`Todo`) grupuje zadania wyłącznie przez nasilenie; nowa zmiana dodaje ortogonalne grupowanie czasowe (Dziś / Jutro / Zaległe) bez usuwania dotychczasowego układu.

## Goals / Non-Goals

**Goals:** Trzy jasne kategorie czasowe z licznikami, wizualne wyróżnienie zaległych zadań, nawigację do obiektu z każdej karty, brak zmian w modelu danych i regułach Firestore, zachowanie `dark:` i testów.

**Non-Goals:** Nowe pola w modelu danych, edycja terminu z poziomu widoku zadań, panel zarządzania terminami, zmiany w `firestore.rules`, Storage, Functions, analityka.

## Decisions

- Grupowanie czasowe jest nakładane na istniejące grupy nasilenia: najpierw kategoria czasowa (Dziś / Jutro / Zaległe / Bez terminu), wewnątrz niej opcjonalnie nasilenie, jeśli dotychczasowy układ tego wymaga.
- Data graniczna obliczana po stronie klienta w lokalnej strefie czasowej użytkownika, aby „dziś” zgadzało się z kalendarzem urządzenia.
- Zaległość wyznaczana przez porównanie daty terminu z datą bieżącą: `dueDate < today` i zadanie niezrobione → Zaległe.
- Styl zaległości: czerwony wykrzyknik i czerwień w etykiecie/karcie, sprawdzalny w `dark:` i `light:`.
- Liczniki per kategoria odświeżane przy każdym przeładowaniu danych zadań.

## Risks / Trade-offs

- **Użytkownicy w różnych strefach czasowych:** granica „dziś/jutro” zależy od zegara urządzenia; zadanie umówione na „jutro” w innej strefie może wyświetlać się inaczej. Akceptowalne, gdyż pszczelarz pracuje na własnym urządzeniu i lokalnym czasie.
- **Zadania bez terminu:** mogłyby byćmyłownie odbierane jako zaległe — rozwiązane przez osobną sekcję „Bez terminu”.
- **Przejście północy:** zadania z kategorii „Dziś” po północy automatycznie stają się zaległe — zamierzone zachowanie, zgodne z definicją zaległości.

## Migration Plan

Brak — zmiana wyłącznie prezentacyjna, wykorzystuje istniejące daty terminów. Wdrożenie nie wymaga migracji danych.
