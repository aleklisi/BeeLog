# Proposal: Akcje w ulu towarowym

## Why

Pszczelarz prowadzący pasiekę towarową wykonuje typowe działania pasieczne: odkład bez matki, odkład z matką, zsyaniec, ścinanie mateczników i miodobranie. Obecnie szczegóły ula towarowego oferują wyłącznie swobodne notatki, więc te działania są rejestrowane niejednolicie, trudno je porównać w czasie i nie da się wygodnie wyeksportować. Funkcja ma dodać szybkie akcje w karcie ula towarowego, z opcjonalnym popupem pytającym o liczbę ramek tam, gdzie ma to znaczenie (odkłady i miodobranie), i zapisywać wynik jako normalną notatkę ula.

## What Changes

- Nowa sekcja **„Akcje”** w karcie ula towarowego (obok sekcji Ustawienia/Przegląd) z pięcioma przyciskami akcji: **Odkład bez matki**, **Odkład z matką**, **Zsyaniec**, **Ścinanie mateczników**, **Miodobranie**.
- Po kliknięciu **Odkład bez matki** lub **Odkład z matką** pojawia się popup z pytaniem o liczbę ramek (pole liczba całkowita ≥ 1), przyciskami **Zapisz** i **Anuluj**. Zapis tworzy jedną notatkę w `hives/{hiveId}/notes` z typem akcji i liczbą ramek.
- Po kliknięciu **Miodobranie** pojawia się popup z pytaniem o liczbę ramek (pole liczba całkowita ≥ 1), przyciskami **Zapisz** i **Anuluj**. Zapis tworzy jedną notatkę z typem akcji i liczbą ramek.
- Po kliknięciu **Zsyaniec** lub **Ścinanie mateczników** zapis tworzy jedną notatkę z typem akcji bez dodatkowego popupu (bez pola ramek).
- Każda notatka zawiera datę, autora (bieżący użytkownik), znacznik czasu, typ akcji i – gdy dotyczy – liczbę ramek, w czytelnym formacie tekstowym.
- Akcje są dostępne wyłącznie dla uli towarowych (nie ulików weselnych) i tylko dla zalogowanego właściciela pasieki.
- Nie tworzy nowej kolekcji ani dokumentów poza istniejącymi notatkami ula; wystarczające są istniejące reguły Firestore.

## Decisions

1. **Zapis jako zwykła notatka:** każda akcja tworzy jedną nową notatkę w `hives/{hiveId}/notes` przez istniejący mechanizm `jsSaveNote`, bez nowej kolekcji Firestore. Historia działań to lista notatek.
2. **Popup tylko dla akcji z ramkami:** odkład bez matki, odkład z matką i miodobranie pytają o liczbę ramek. Zsyaniec i ścinanie mateczników zapisują się bezpośrednio bez popupu.
3. **Liczba ramek wymagana, ≥ 1:** pole ramek w popupie jest wymagane i musi być liczbą całkowitą większą lub równą 1; nieprawna wartość blokuje zapis i pokazuje komunikat.
4. **Brak automatycznego zapisu ani szkicu:** popup zapisuje się tylko po kliknięciu Zapisz; anulowanie nie tworzy notatki; nie ma zapisywania w `localStorage` ani Firestore przed potwierdzeniem.
5. **Dostępność i język:** wszystkie etykiety, komunikaty i nagłówki dostępne w języku polskim i angielskim; obsługa klawiatury, fokus, ciemny motyw i wąskie ekrany zgodnie z istniejącymi standardami UI.
6. **Brak nowych uprawnień:** akcje działają w ramach istniejących uprawnień właściciela pasieki i ula; nie dodaje się publicznego dostępu, Cloud Functions ani nowych indeksów.

## Capabilities

### New Capabilities
- `akcje-ule-towarowe`: szybkie rejestrowanie działań pasiecznych w ulu towarowym (odkład bez/z matką, zsyaniec, ścinanie mateczników, miodobranie) z opcjonalnym popupem liczby ramek i zapisywaniem jako notatki ula.

### Modified Capabilities
- Brak (nowa sekcja w istniejącej karcie ula towarowego).

## Impact

- Affected specs: `akcje-ule-towarowe` (nowa).
- Affected code: `frontend/src/Types/Core.elm` (typy akcji, stan popupu), `frontend/src/Types/Decoders.elm`, `frontend/src/Main.elm` (komunikaty, zapis notatki), `frontend/src/Views/HiveDetail.elm` (sekcja Akcje i przyciski), `frontend/src/I18n.elm` (PL/EN), `frontend/src/index.js` (porty, stan E2E), testy `frontend/tests/` i `e2e/`.
- Bez zmian: `firestore.rules`, `firestore.indexes.json`, Cloud Functions, publiczne widoki, uliki weselne.
- Wymagane testy: `make elm_test`, `make e2e_test`, `make rules_test`, `make test_openspec`.
