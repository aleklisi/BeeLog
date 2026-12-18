# Propozycja: Zbiorcze włączanie poławiania pyłku w pasiece towarowej

## Why
Dodanie w ustawieniach pasieki towarowej (modal edycji pasieczyska) zbiorczego sterowania poławiaczem pyłku: selektora **„Poławiacz pyłku dla całej pasieki”** (powałkowy / dennicowy / brak) i przycisku **„Zastosuj do wszystkich uli”** z potwierdzeniem pokazującym liczbę uli. Jedna operacja ustawia typ poławiacza we wszystkich ulach pasieki — także w tych spoza aktualnie wczytanej strony paginacji — oraz włącza albo wyłącza poławianie na poziomie pasieki (`pollenTrappingEnabled`). Dzięki temu użytkownik nie musi otwierać zakładki „Ustawienia” w każdym ulu osobno.

Zmiana jest deltą do `wlaczanie-polawiania-pylku-pasieki-towarowej` i `polawianie-pylku-ule-towarowe`: wykorzystuje istniejące pola `pollenTrap`, `pollenTrapSince`, `lastPollenCollectionDate` i `pollenTrappingEnabled`, nie dodaje nowych kolekcji ani pól dokumentu pasieki. Dodaje wyłącznie zbiorczy przepływ zapisu i potwierdzenia.

## What Changes
1. **Sekcja zbiorczego poławiacza w modalu edycji pasieki towarowej** (`Views/Modals.elm`, `showEditApiaryModal`, wyłącznie `apiaryType /= "trutowisko"`):
   - Selektor `data-testid="apiary-bulk-pollen-trap-select"` z opcjami: „Wybierz…” (wartość pusta, domyślna), „Powałkowy”, „Dennicowy”, „Brak (wyłącz na całej pasiece)”.
   - Przycisk `data-testid="apiary-bulk-pollen-trap-apply"` „Zastosuj do wszystkich uli”, nieaktywny przy pustym wyborze albo `hiveCount = 0`.
   - Sekcja nie występuje w modalu tworzenia pasieki ani dla trutowiska.
2. **Dialog potwierdzenia** (`role="dialog"`, `data-testid="apiary-bulk-pollen-trap-confirm-dialog"`) z nazwą pasieki, wybranym poławiaczem i liczbą uli z `hiveCount`; przyciski „Anuluj” i „Zastosuj” (dla „Brak” — „Wyłącz poławiacz”). Anulowanie i Escape nie zapisują niczego i przywracają fokus.
3. **Zbiorczy zapis typu poławiacza**:
   - Typ `powałkowy`/`dennicowy`: wszystkim ulom pasieki ustawiany jest `pollenTrap`; ulom bez poławiacza lub z innym typem ustawiane jest `pollenTrapSince = currentDate` i czyszczone `lastPollenCollectionDate`; ulom z już ustawionym tym samym typem daty pozostają bez zmian; `pollenTrappingEnabled = true`.
   - „Brak”: wszystkim ulom pasieki czyszczone są `pollenTrap`, `pollenTrapSince` i `lastPollenCollectionDate`; `pollenTrappingEnabled = false`.
   - Zapis obejmuje wszystkie ule pasieki (zapytanie do Firestore + batch), nie tylko wczytaną stronę listy.
   - Notatki pobrań, tag `pylek` i interwały pasieki pozostają bez zmian.
4. **Natychmiastowa spójność UI**: po zastosowaniu aktualizowany jest lokalny stan uli i pasieki, checkbox `apiary-pollen-trapping-toggle` w otwartym modalu przyjmuje wartość zgodną z operacją, a karty uli, alerty `(!)` i widok „Do zrobienia” przeliczają się bez przeładowania.

## Poza zakresem
- Automatyczne dziedziczenie poławiacza przez ule utworzone później (wymagałoby nowego pola domyślnego na pasiece i osobnej decyzji produktowej).
- Zmiana interwałów opróżniania, logiki alertów `(!)` i reguł To-Do — obowiązują dotychczasowe zasady z `polawianie-pylku-ule-towarowe`.
- Kasowanie notatek pobrań, historii zbiorów, taga `pylek` lub interwałów przy wyborze „Brak”.
- Globalny przełącznik poławiania w Ustawieniach konta (pozostaje bez zmian).
- Trutowiska i uliki weselne.
- Zmiany w `firestore.rules` — zapis odbywa się w ramach dotychczasowych reguł właściciela pasieki i uli; koordynacja z `apiary-sharing-between-users` jest opisana w `design.md` jako zadanie nieblokujące.

## Decisions
1. **Selektor typu + przycisk „Zastosuj do wszystkich uli” (1A):** Zbiorcze sterowanie w modalu edycji pasieki towarowej przyjmuje jawny typ poławiacza (powałkowy / dennicowy / brak), bo typ jest potrzebny do wyliczania interwałów i alertów `(!)`. Sam checkbox bez typu nie wystarcza. Odrzucone: checkbox z domyślnym typem dennicowym (niejasne, co dzieje się z ulami z innym poławiaczem) oraz akcje poza modalem edycji (użytkownik wskazał ustawienia pasieczyska).
2. **Nadpisanie wszystkich uli, reset dat tylko przy zmianie (2A):** Zastosowanie typu nadpisuje `pollenTrap` wszystkim ulom pasieki. Ulom ze zmienionym lub nowo ustawionym typem ustawiany jest `pollenTrapSince = currentDate` i czyszczone `lastPollenCollectionDate` (spójnie z pojedynczą zmianą `UpdatePollenTrap`), a ulom z już ustawionym tym samym typem daty pozostają bez zmian (operacja idempotentna). „Brak” czyści wszystkie trzy pola. Notatki pobrań nie są ruszane.
3. **Typ włącza bramkę, „Brak” wyłącza całość (3A):** Zastosowanie `powałkowy`/`dennicowy` ustawia `pollenTrappingEnabled = true`; „Brak” ustawia `pollenTrappingEnabled = false`. Dotychczasowy tick „Włącz poławianie pyłku” pozostaje niezależną bramką — jego ręczne odznaczenie nadal nie kasuje danych uli, zgodnie z `wlaczanie-polawiania-pylku-pasieki-towarowej`.
4. **Osobne potwierdzenie z liczbą uli (4A):** „Zastosuj do wszystkich uli” otwiera dialog potwierdzenia z liczbą uli z `hiveCount` i nazwą pasieki; operacja zapisuje się natychmiast po potwierdzeniu, niezależnie od przycisku „Zapisz” modala edycji. Po sukcesie checkbox w szkicu modala jest synchronizowany, aby późniejszy „Zapisz” nie cofnął bramki.
5. **Nowe ule nie dziedziczą poławiacza (5A):** Zbiorcze ustawienie dotyczy istniejących uli w chwili operacji. Ule utworzone później startują z `pollenTrap = "brak"` i wymagają ponownego zastosowania zbiorczego albo ustawienia per ul. Świadomie poza zakresem tej zmiany.
