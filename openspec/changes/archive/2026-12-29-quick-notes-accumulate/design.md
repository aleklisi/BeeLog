# Design: Szybkie notatki dopisują tekst i tagi do roboczej notatki

## Decisions

1. **Model roboczej notatki:** formularz notatki trzyma tekst (`newNoteText`) i `draftNoteTags : List String`. Szybkie notatki modyfikują te pola zamiast wywoływać zapis.
2. **Zapis:** przycisk „Zapisz notatkę” zapisuje `draftNoteText` i `draftNoteTags` jako jedną notatkę, po czym czyści robocze pola.
3. **„Dodaj pogodę”:** staje się jedną z szybkich notatek; po pobraniu pogody dopisuje linię i tag `weather`/`pogoda` do roboczej notatki; nie duplikuje linii przy ponownym kliknięciu.
4. **Tagi:** deduplikacja tagów w liście roboczej; akcje matki dodają `matka`, miodobranie `przeglad`, a pogoda `pogoda` (alias `weather`).
5. **Pogoda w UI:** kontrolka „Dodaj pogodę” znajduje się przy szybkich notatkach i aktualizuje roboczą notatkę.
6. **Pobranie pyłku:** zachowuje dedykowany zapis rekordu zbioru z tagiem `pylek`; nie jest zwykłą akcją notatkową.

## Impact

- Brak zmian Firestore.
