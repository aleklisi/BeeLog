# Zadania: Ramka hodowlana z NFC i inteligentnym routingiem

- [x] Zaktualizować model danych Elm oraz dekodery Firestore dla nowego zasobu ramki hodowlanej (`BreedingFrame`: numer, liczba larw do przełożenia, kod NFC).
- [x] Zaimplementować moduł zarządzania ramkami hodowlanymi w interfejsie (dodawanie, edycja, usuwanie, generowanie i kopiowanie linku NFC).
- [x] Zaktualizować model serii hodowlanych (`QueenRearingBatch`) oraz formularze tworzenia i edycji serii tak, aby każda seria wymagała wyboru konkretnej ramki hodowlanej z tagiem NFC.
- [x] Zaimplementować logikę inteligentnego routingu NFC dla ramki hodowlanej (aktywna seria -> najbliższa zaplanowana seria -> lista serii hodowlanych).
- [x] Dodać testy jednostkowe w Elm weryfikujące poprawność routingu NFC oraz powiązanie ramek z seriami hodowlanymi.
- [x] Zaktualizować oficjalną specyfikację `queen-rearing` w katalogu `openspec/specs/queen-rearing/spec.md`.
