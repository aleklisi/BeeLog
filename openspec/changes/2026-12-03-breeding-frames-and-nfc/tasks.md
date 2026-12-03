# Zadania: Ramka hodowlana z NFC i inteligentnym routingiem

- [ ] Zaktualizować model danych Elm oraz dekodery Firestore dla nowego zasobu ramki hodowlanej (`BreedingFrame`: numer, liczba larw do przełożenia, kod NFC).
- [ ] Zaimplementować moduł zarządzania ramkami hodowlanymi w interfejsie (dodawanie, edycja, usuwanie, generowanie i kopiowanie linku NFC).
- [ ] Zaktualizować model serii hodowlanych (`QueenRearingBatch`) oraz formularze tworzenia i edycji serii tak, aby każda seria wymagała wyboru konkretnej ramki hodowlanej z tagiem NFC.
- [ ] Zaimplementować logikę inteligentnego routingu NFC dla ramki hodowlanej (aktywna seria -> najbliższa zaplanowana seria -> lista serii hodowlanych).
- [ ] Dodać testy jednostkowe w Elm weryfikujące poprawność routingu NFC oraz powiązanie ramek z seriami hodowlanymi.
- [ ] Zaktualizować oficjalną specyfikację `queen-rearing` w katalogu `openspec/specs/queen-rearing/spec.md`.
