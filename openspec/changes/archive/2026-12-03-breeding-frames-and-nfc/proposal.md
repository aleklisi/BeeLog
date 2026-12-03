# Propozycja: Zasób ramki hodowlanej z kodem NFC i inteligentnym routingem do serii hodowlanych

## Dlaczego

W procesie wychowu matek pszczelich pszczelarz operuje konkretnymi ramkami hodowlanymi (przełożenie larw), które wymagają śledzenia numeru, liczby larw do przełożenia oraz indywidualnego tagu NFC. Obecnie serie hodowlane nie są powiązane z fizycznymi ramkami hodowlanymi, co uniemożliwia szybką identyfikację w terenie przy ulu startera/finishera lub w cieplarce za pomocą tagu NFC oraz śledzenie historii danej ramki.

## Co się zmienia

- **Nowy zasób - Ramka hodowlana**: Dodanie zasobu ramki hodowlanej (`ramka hodowlana`), gdzie każda ramka posiada:
  - numer identyfikacyjny (`numer`),
  - liczbę larw do przełożenia (`liczba larw do przełożenia`),
  - unikalny kod NFC / tag NFC (`kod NFC` / `nfcLink`).
- **Wymóg ramki w serii hodowlanej**: Zaktualizowanie propozycji i specyfikacji serii hodowlanych tak, aby każda seria hodowlana wymagała przypisania konkretnej ramki hodowlanej z konkretnym tagiem NFC.
- **Inteligentny routing NFC dla ramki hodowlanej**: Zeskanowanie kodu NFC ramki hodowlanej działa analogicznie do ulików weselnych, z zachowaniem następującej hierarchii nawigacji:
  1. Jeśli ramka bierze obecnie udział w aktywnej serii hodowlanej (np. `W_STARTERZE`, `W_FINISHERZE`, `W_CIEPLARCE`), skanowanie przenosi bezpośrednio do tej aktywnej serii.
  2. Jeśli ramka nie bierze udziału w żadnej aktywnej serii, ale posiada zaplanowaną serię (`ZAPLANOWANA`), przenosi do najbliższej zaplanowanej serii.
  3. Jeśli ramka nie bierze udziału w żadnej aktywnej ani zaplanowanej serii, przenosi do ogólnej listy serii hodowlanych (`QueenRearing`).

## Wpływ

- Zmieniana specyfikacja: `queen-rearing` oraz `nfc-and-data`.
- Model danych wychowu matek oraz serii hodowlanych w Elm i Firestore.
- Interfejs użytkownika: zarządzanie ramkami hodowlanymi, formularze serii hodowlanych z wyborem ramki, obsługa tagów i linków NFC, oraz obsługa routingu przy skanowaniu NFC.
