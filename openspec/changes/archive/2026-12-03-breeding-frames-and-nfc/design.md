# Projekt techniczny: Ramka hodowlana z NFC i inteligentnym routingiem

## Architektura danych

1. **Model zasobu Ramka Hodowlana (`BreedingFrame`)**:
   - `id`: Unikalny identyfikator (np. ID dokumentu w Firestore).
   - `number`: Numer ramki (String/Int, np. "RF-01").
   - `larvaeCount`: Liczba larw do przełożenia (Int).
   - `nfcLink`: Pełny link NFC (np. `https://beelog.app/#breeding-frame/{frameId}` lub powiązany z tagiem NFC).
   - `nfcTagId`: Identyfikator tagu NFC.

2. **Powiązanie w serii hodowlanej (`QueenRearingBatch`)**:
   - Pole `breedingFrameId` (String): ID przypisanej ramki hodowlanej.
   - Każda seria hodowlana wymaga podania konkretnej ramki hodowlanej.

## Algorytm routingu NFC dla ramki hodowlanej

Gdy użytkownik skanuje tag NFC ramki hodowlanej w aplikacji (lub otwiera aplikację przez link NFC ramki), system wykonuje zapytanie i określa docelowy widok według następujących reguł priorytetowych:
1. **Aktywna seria**: Sprawdzenie, czy ramka jest przypisana do serii hodowlanej o stanie aktywnym (`W_STARTERZE`, `W_FINISHERZE`, `W_CIEPLARCE`). Jeśli tak, następuje nawigacja do widoku szczegółów tej aktywnej serii.
2. **Najbliższa zaplanowana seria**: Jeśli ramka nie bierze udziału w aktywnej serii, system wyszukuje serie w stanie `ZAPLANOWANA` przypisane do tej ramki i wybiera tę z najwcześniejszą datą rozpoczęcia (grafting date). Następuje nawigacja do szczegółów tej zaplanowanej serii.
3. **Lista serii**: Jeśli ramka nie jest powiązana z żadną aktywną ani zaplanowaną serią, nawigacja kieruje do ogólnego widoku zarządzania serii hodowlanych (`QueenRearing`).

## Bezpieczeństwo i spójność danych
- Walidacja unikalności numerów ramek hodowlanych oraz tagów NFC.
- Zabezpieczenie przed usunięciem ramki przypisanej do aktywnej serii hodowlanej.
