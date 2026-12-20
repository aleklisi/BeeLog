# Tasks: Ujednolicenie wyglądu elementów UI

## Etap 1 — Fundament: tokeny i katalog komponentów
- [ ] 1.1 Zinwentaryzować wszystkie klasy i style inline używane dla przycisków, pól, kart, nagłówków, zakładek, modali, tabel/list, pustych stanów i badge w `frontend/src/Views/**` oraz `frontend/src/styles.css`; zapisać listę legacy klas i ich mapowanie na role `.ui-*`.
- [ ] 1.2 Dodać w `frontend/src/styles.css` tokeny (zmienne CSS lub klasy) dla odstępów, promieni, cieni, wysokości kontrolek i typografii na podstawie obecnych wartości; zachować paletę kolorów bez zmian.
- [ ] 1.3 Rozszerzyć `frontend/src/Ui/Components.elm` o brakujące komponenty/funkcje: nagłówek sekcji, zakładki, puste stany, badge, wiersz tabeli/listy, warianty rozmiarów i ról; zachować istniejące API bez łamiących zmian.
- [ ] 1.4 Dodać/uzupełnić klasy `.ui-*` w `styles.css` dla nowych komponentów wraz z odpowiednikami `.dark` i stanami `hover`/`focus-visible`/`active`/`disabled`.
- [ ] 1.5 Dodać testy jednostkowe Elm dla `Ui.Components` (generowane klasy ról i rozmiarów, nowe komponenty).

## Etap 2 — Migracja przycisków i pól formularzy
- [ ] 2.1 Zmigrować widoki prywatne (`ApiaryList`, `PasieczyskoTowarowe`, `HiveDetail`, `Trutowisko`, `UlikDetail`, `QueenRearing*`, `QueenAvailability`, `Performance`, `Todo`, `Settings`, `Modals`, `Header`, `Notifications`, `ConsentBanner`) do ról `ui-btn-*` i klas `ui-input`/`ui-select`/`ui-textarea`/`ui-label`.
- [ ] 2.2 Zmigrować widoki publiczne i wspólne (`Landing`, `Login`, `PublicDirectory`, `PublicProfile`, `PublicHeader`, `PrivacyPolicy`, `NotFound`, `Access`) do tych samych ról i klas.
- [ ] 2.3 Zastąpić/aliasować legacy klasy przycisków i pól (`settings-*`, `save-action`, `secondary-action`, `destructive-action`, `qr-custom-btn`) wspólnymi klasami; utrzymać aliasy tylko tymczasowo, jeśli wymagają ich istniejące testy.
- [ ] 2.4 Uprościć selektory `button:not(...)` w `styles.css` po migracji, pozostawiając fallback dla zwykłych `<button>`.

## Etap 3 — Migracja kart, sekcji, nagłówków, zakładek, modali i stanów pustych
- [ ] 3.1 Zastąpić ad-hoc karty/podkarty klasami `ui-card`/`ui-subcard` we wszystkich widokach; usunąć zbędne style inline.
- [ ] 3.2 Ujednolicić nagłówki stron (`pageHeader`) i sekcji (`ui-section-header`) oraz zwijane sekcje (`collapsibleSection`) we wszystkich widokach.
- [ ] 3.3 Ujednolicić paski zakładek (pasieka towarowa, trutowisko, karta ula, ustawienia, hodowla matek) do wspólnego komponentu/klas `ui-tabs`/`ui-tab` z `aria-selected`/`aria-current` i obsługą wąskich ekranów.
- [ ] 3.4 Ujednolicić modale do `modalView` (`ui-modal-backdrop`/`ui-modal-panel`) z zachowaniem `role="dialog"`, `aria-modal`, przewijania i zamykania.
- [ ] 3.5 Ujednolicić puste stany, tabele/listy i badge do wspólnych klas; sprawdzić widoki hodowli matek, zasobów, wydajności i zadań.
- [ ] 3.6 Zweryfikować, że wyjątki domenowe (NFC, Voice, MatingState, Korpus, tagi notatek, kolory dynamiczne) zachowują kolory i dziedziczą wymiary/stany.

## Etap 4 — Testy strażnicze, E2E i weryfikacja wizualna
- [ ] 4.1 Dodać test strażniczy (Elm lub skrypt w `make elm_test`/`make test_openspec`) sprawdzający: import `Ui.Components` we wszystkich widokach oraz brak zakazanych legacy klas w `frontend/src/Views/**`.
- [ ] 4.2 Dodać testy E2E/DOM potwierdzające wspólne klasy ról na reprezentatywnych widokach (lista pasieczysk, karta ula, ustawienia, hodowla matek, zadania, katalog publiczny, landing) w motywie jasnym i ciemnym.
- [ ] 4.3 Ręcznie zweryfikować wygląd na telefonie (do 639px) i laptopie (od 768px) w obu motywach; poprawić znalezione niespójności.
- [ ] 4.4 Uruchomić `make elm_test`, `make e2e_test`, `make test_openspec` i doprowadzić do zielonego stanu.
- [ ] 4.5 Zaktualizować `CHANGELOG.md`, sprawdzić `README.md` (oczekiwane: bez zmian) i zaktualizować `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (oznaczyć status zmiany).

## Kryteria akceptacji
- Wszystkie widoki w `frontend/src/Views/**/*.elm` importują `Ui.Components` i nie zawierają zakazanych legacy klas.
- Przyciski, pola, karty, nagłówki, zakładki, modale, puste stany i badge mają wspólne klasy i spójne wymiary/odstępy/stany w obu motywach.
- Paleta i role kolorów oraz wszystkie `data-testid`, etykiety i zachowania są zachowane.
- `make test_all` przechodzi.

## Uzupełnienie konsolidacji interakcji
- [x] 5.1 Ujednolicić reorder kart pasieczysk i uli: przeciąganie całej karty bez osobnego uchwytu; zachować reorder klawiaturą, fokus, usuwanie i otwieranie szczegółów.
- [x] 5.2 Zweryfikować scenariusze przeciągania, sterowania klawiaturą i akcji karty przez `make e2e_test` oraz walidację OpenSpec.
