# Notatki i pytania

## Decyzje (potwierdzone)

1. Data graniczna obliczana po stronie klienta w lokalnej strefie czasowej użytkownika (źródło: proposal.md, Decision 1).
2. Granica „jutro” to kolejny dzień kalendarzowy w lokalnej strefie czasowej (proposal.md, Decision 2).
3. Zaległość: `dueDate < today` i zadanie niezrobione (proposal.md, Decision 3).
4. Brak terminu → osobna sekcja „Bez terminu”, niezaległe (proposal.md, Decision 4).
5. Wykonane zadania znikają z widoku, niezależnie od kategorii (proposal.md, Decision 5).
6. Brak zmian w modelu danych i `firestore.rules` (proposal.md, Decision 6).

## Pytania otwarte

Brak pytań blockingowych. Wszystkie decyzje potrzebne do implementacji są potwierdzone w `proposal.md` i `design.md`.

## Pominięte obszary z checklisty Grill me

- Cloud Firestore / model danych: celowo pominięte — zmiana nie dotyka danych (decyzja 6), brak nowych kolekcji i reguł.
- Uprawnienia i bezpieczeństwo: brak zmian — brak nowych endpointów i reguł.
- Offline / PWA / urządzenia mobilne: działa na istniejących danych, brak nowych zapytań sieciowych.
- Wydajność i koszt odczytów/zapisów: brak dodatkowych odczytów — grupowanie po stronie klienta na już załadowanych zadaniach.
