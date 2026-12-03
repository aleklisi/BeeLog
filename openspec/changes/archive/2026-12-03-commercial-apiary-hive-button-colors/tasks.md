# Tasks

## 1. Style pasieczysk i listy uli

- [x] 1.1 Dodać współdzielone semantyczne warianty kolorów (`ui-btn-primary`, `ui-btn-secondary`, `ui-btn-destructive`) dla akcji pasieczysk i zastosować je do tworzenia, nawigacji, zmiany nazwy i usuwania; zweryfikować hover, focus i kontrast w obu motywach oraz testy widoku przez właściwy cel `make`.
- [x] 1.2 Zastosować neutralny uchwyt i wyróżnienie przeciąganej karty (`ui-card-dragging`) w widokach pasieczysk i uli; zweryfikować drag-and-drop, brak aktywacji akcji karty podczas przeciągania oraz testy przez właściwy cel `make`.

## 2. Style szczegółów ula

- [x] 2.1 Zastosować warianty semantyczne (`ui-btn-primary`, `ui-btn-secondary`, `ui-btn-destructive`, `ui-btn-nfc`, `ui-btn-voice`) do akcji tworzenia, edycji, nawigacji, zapisu, anulowania, usuwania oraz obsługi NFC i dyktowania; zweryfikować przypisanie roli, czytelność w jasnym i ciemnym motywie oraz testy przez właściwy cel `make`.
- [x] 2.2 Zaktualizować testy UI dla akcji szczegółów ula, motywów i fokusu klawiatury; uruchomić odpowiedni cel Make, np. `make elm_test` lub `make e2e_test`.

## 3. Walidacja zmiany

- [x] 3.1 Uruchomić `make test_openspec` i potwierdzić poprawność delt oraz spójność capability.
- [x] 3.2 Obejrzeć widoki pasieczyska i ula w obu motywach oraz sprawdzić kontrast, hover, focus i wyróżnienie przeciągania.
