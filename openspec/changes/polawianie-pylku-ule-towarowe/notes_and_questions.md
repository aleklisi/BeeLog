# Notatki i pytania — Poławianie pyłku w ulu towarowym

## Fakty ustalone z kodu i specyfikacji (AI-resolvable)
1. **Zakładka „Poławianie pyłku” już istnieje warunkowo:** `frontend/src/Hive/DetailTabs.elm` (linia 31) wyświetla `PollenTab`, gdy `String.trim hive.pollenTrap /= "" && hive.pollenTrap /= "brak"`. W `frontend/src/Views/HiveDetail.elm` (linia 426) znajduje się obecnie placeholder `pollenPlaceholderView`, a wybór typu poławiacza (`brak`, `powałkowy`, `dennicowy`) jest w zakładce „Ustawienia” (`hive-pollen-trap-select`).
2. **Szybka notatka (akcje ula):** `frontend/src/Update/HiveActions.elm` oraz `openspec/specs/akcje-ule-towarowe/spec.md` definiują 5 akcji (`HiveAction`), z czego akcje bez popupu zapisują notatkę bezpośrednio z `model.currentDate` w `hives/{hiveId}/notes` przez `jsSaveNote`.
3. **Tagi notatek:** `frontend/src/Notes/Tags.elm` oraz `openspec/specs/hive-note-tagging/spec.md` definiują 6 tagów (`warroza`, `karmienie`, `matka`, `przeglad`, `leczenie`, `todo`) i `maxNoteTags = 6`.
4. **Ustawienia pasieki towarowej:** edycja pasieki znajduje się w `Views/Modals.elm` (`showEditApiaryModal`), obsługiwana przez `Update/Apiary.elm`, `Ports.elm` (`jsUpdateApiary`) oraz `frontend/src/js/apiaries.mjs` (obecnie zawiera nazwę, metodę warrozy dla pasiek innych niż `trutowisko` i link NFC).
5. **Podwidoki i wykres pasieki towarowej:** `Views/PasieczyskoTowarowe.elm` posiada pasek podwidoków (`Ule`, `Monitorowanie warrozy`) oraz wykres SVG (`Varroa/Chart.elm`) z zakresem dat Od/Do i akcją `VarroaWholeSeason` (`03-01`..`11-30`).
6. **Alerty `(!)`:** `Views/PasieczyskoTowarowe.elm` (linia 282) wyświetla `hive-todo-indicator` (`!`) dla taga `todo`, a `Views/ApiaryList.elm` (linia 172) wyświetla `apiary-attention-alert` (`!`).

## Decyzje (potwierdzone w przeglądzie Grill me)
1. **Decyzja 1 (opcja A):** Wszystkie pobrania pyłku (formularz i szybka akcja) zapisywane są wyłącznie jako notatki w `hives/{hiveId}/notes` ze znacznikiem `[BeeLog pylek v1]`, polem pomocniczym `pollenCollection == true` i tagiem `pylek`. Obie ścieżki zasilają listę w zakładce „Poławianie pyłku”, wykres i resetują alert `(!)`.
2. **Decyzja 2 (opcja A):** Przy ustawieniu poławiacza (`/= "brak"`) zapisywane jest `pollenTrapSince` na dokumencie ula; alert `(!)` pojawia się po upływie `>= X` (dennicowy) lub `>= Y` (powałkowy) dni od ostatniego pobrania lub od `pollenTrapSince` (gdy brak wcześniejszych pobrań; starsze ule bez `pollenTrapSince` i bez pobrań startują od pierwszego pobrania lub ponownego wyboru poławiacza). Alert widoczny jest na karcie ula w pasiece towarowej oraz w widoku „Do zrobienia”.
3. **Decyzja 3 (opcja A + doprecyzowanie `100 g`):** Zakładka „Poławianie pyłku” obok „Monitorowanie warrozy” jest widoczna zawsze dla pasiek towarowych. Szybka akcja „Pobrano pyłek” zapisuje dzisiejszą datę i domyślną ilość `100 g`, więc każdy wpis pojawia się na wykresie. Selektor uli to `<select>` „Wszystkie ule” / konkretny ul nad wykresem.
4. **Decyzja 4 (opcja A):** Nowy tag ma klucz `pylek`, etykietę PL „Pyłek” / EN „Pollen” i kolor fioletowy (`maxNoteTags = 7`). Przycisk szybkiej akcji „Pobrano pyłek” w sekcji „Szybka notatka” jest widoczny wyłącznie dla uli z ustawionym poławiaczem (`pollenTrap /= "brak"`).

## Otwarte pytania
- Brak otwartych pytań blokujących. Wszystkie wymagania zostały rozstrzygnięte w przeglądzie Grill me.

## Checklist obszarów Grill me (ocena końcowa)
- **Zachowanie produktu i przepływ użytkownika:** Spójny przepływ między Ustawieniami ula (typ poławiacza), „Szybką notatką” (1-klik `100 g`), zakładką „Poławianie pyłku” (formularz + historia), listą uli / „Do zrobienia” (alert `(!)`) oraz podwidokiem wykresu pasieki.
- **Model danych oraz Cloud Firestore:** Brak nowych kolekcji; wykorzystanie `hives/{hiveId}/notes` z polem `pollenCollection == true`, rozszerzenie dokumentu pasieki (`pollenBottomTrapIntervalDays`, `pollenTopTrapIntervalDays`) oraz ula (`pollenTrapSince`) z tolerancyjnymi dekoderami bez migracji.
- **Uprawnienia i bezpieczeństwo:** Brak zmian w `firestore.rules` — obowiązują dotychczasowe reguły własności pasieki, uli i notatek.
- **Przypadki brzegowe i stany błędów:** Obsłużone daty przyszłe, liczby ujemne i nieliczbowe, separator `,`/`.`, brak historii pobrań w starszych ulach, stany ładowania/błędu/pusty na liście i wykresie, zakres dat Od > Do.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** Wszystkie kontrolki i chip taga `pylek` muszą wspierać tryb ciemny i jasny, obsługę klawiatury oraz minimalny rozmiar dotyku `>= 44 px`, a zapis notatek korzysta z istniejącego mechanizmu Firestore/E2E.
- **Wydajność oraz koszt odczytów i zapisów:** Zamiast pobierania wszystkich notatek wszystkich uli przy wejściu do pasieki, zapytanie o notatki pyłkowe używa pola `pollenCollection == true` (lub cache’u pasieki) analogicznie do `varroaMeasurement == true`.
- **Testy i kryteria akceptacji:** Wymagane testy jednostkowe Elm (tagi, walidacja formularza, kalkulacja alertu `(!)`, zakres „Cały sezon” `03-01`..`09-30`) oraz scenariusze E2E per widok (`make elm_test`, `make e2e_test`, `make test_openspec`).
