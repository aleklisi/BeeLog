# Propozycja: Poławianie pyłku w ulu towarowym

## Cel
Wdrożenie pełnej obsługi poławiania pyłku w ulach towarowych, zastępującej dotychczasowy placeholder w zakładce „Poławianie pyłku” (dodany w `karta-ula-towarowego-zakladki`), dodającej szybkie rejestrowanie pobrania pyłku, dedykowany tag notatek, alerty opróżniania poławiacza, konfigurację interwałów w ustawieniach pasieki towarowej oraz wykres zbiorów pyłku w widoku pasieki.

## Zakres zmian
1. **Szybka akcja „Pobrano pyłek”** w sekcji „Szybka notatka” karty ula towarowego:
   - Widoczna tylko dla uli z ustawionym poławiaczem (`pollenTrap /= "brak"`).
   - Jedno kliknięcie zapisuje notatkę pobrania pyłku z dzisiejszą datą (`currentDate`) i domyślną ilością `100 g` (bez popupu).
2. **Nowy tag notatek na poławianie pyłku** (`pylek`):
   - Dodanie 7. predefiniowanego taga (`pylek`, PL: „Pyłek”, EN: „Pollen”, kolor fioletowy) w `Notes/Tags.elm` (limit tagów zwiększony z 6 do 7), z obsługą trybu jasnego i ciemnego oraz filtrowaniem na liście notatek.
3. **Zakładka „Poławianie pyłku” w karcie ula towarowego**:
   - Zastąpienie placeholdera krótkim formularzem pobrania pyłku:
     - Data pobrania pyłku (`YYYY-MM-DD`, domyślnie dziś, nie późniejsza niż dziś).
     - Szacowana ilość pobranego pyłku (w gramach, liczba nieujemna `>= 0`).
   - Odfiltrowana lista zapisanych notatek poławiania pyłku pod formularzem (analogicznie do pozostałych zakładek specjalnych).
4. **Konfiguracja interwałów opróżniania w ustawieniach pasieki towarowej**:
   - W edycji pasieki towarowej dwa pola liczbowe (`>= 1` dzień):
     - Co ile dni opróżniać poławiacz dennicowy (domyślnie `2`).
     - Co ile dni opróżniać poławiacz powałkowy (domyślnie `7`).
5. **Alert `(!)` o konieczności opróżnienia poławiacza**:
   - Jeśli ul ma założony poławiacz (`dennicowy` lub `powałkowy`) i od ostatniego pobrania pyłku (lub od `pollenTrapSince`, jeśli nie było jeszcze pobrania) minęło `>= X` (dennicowy) lub `>= Y` (powałkowy) dni, na karcie ula w pasiece towarowej oraz w widoku „Do zrobienia” wyświetlany jest alert o konieczności opróżnienia poławiacza.
6. **Podwidok „Poławianie pyłku” w pasiece towarowej (obok „Monitorowanie warrozy”)**:
   - Widoczny zawsze dla pasiek towarowych.
   - Wykres przedstawiający ilość pobranego pyłku (g) w kolejnych datach dla uli pasieki.
   - Zakres dat „Od” / „Do” oraz przycisk „Cały sezon” ustawiający zakres `YYYY-03-01` – `YYYY-09-30` (1 marca – 30 września).
   - Selektor `<select>` „Wszystkie ule” albo konkretny ul.

## Poza zakresem
- Uliki weselne i trutowiska (poławiacz pyłku dotyczy wyłącznie uli towarowych).
- Eksport CSV zbiorów pyłku.
- Globalny przełącznik modułu poławiania pyłku w Ustawieniach konta.

## Decisions
1. **Model danych notatek i spójność ścieżek (1A):** Wszystkie pobrania pyłku — zarówno z formularza w zakładce „Poławianie pyłku”, jak i z szybkiej akcji „Pobrano pyłek” — zapisywane są wyłącznie jako notatki w `hives/{hiveId}/notes` ze stałym markerem `[BeeLog pylek v1]`, polem pomocniczym `pollenCollection == true` oraz automatycznie przypiętym tagiem `pylek`. Obie ścieżki pojawiają się na odfiltrowanej liście zakładki „Poławianie pyłku”, na wykresie zbiorów oraz resetują licznik dni do alertu `(!)`. Nie są tworzone nowe kolekcje ani zmieniane reguły `firestore.rules`.
2. **Warunek startowy i miejsca wyświetlania alertu `(!)` (2A):** Przy ustawieniu lub zmianie typu poławiacza na inny niż `"brak"` na dokumencie ula zapisywana jest data `pollenTrapSince` (`YYYY-MM-DD`). Alert `(!)` pojawia się, gdy ul ma poławiacz inny niż `"brak"` i od ostatniego pobrania pyłku (albo od `pollenTrapSince`, gdy brak pobrań; dla starszych uli bez `pollenTrapSince` i bez pobrań — od pierwszego pobrania lub ponownego wyboru typu) minęło `>= X` dni dla poławiacza dennicowego lub `>= Y` dni dla powałkowego. Alert wyświetla się na karcie ula na liście uli pasieki towarowej oraz w widoku „Do zrobienia” (`TodoView`), bez dodawania osobnego alertu na liście pasiek (`ApiaryList`).
3. **Podwidok pasieki, ilość z szybkiej akcji i selektor uli (3A + doprecyzowanie 100 g):** Zakładka „Poławianie pyłku” obok „Monitorowanie warrozy” jest widoczna zawsze w każdej pasiece towarowej (niezależnie od aktualnie założonych poławiaczy). Szybka akcja „Pobrano pyłek” zapisuje dzisiejszą datę oraz domyślną ilość `100 g`, dzięki czemu wszystkie wpisy (zarówno z formularza, jak i szybkiej akcji) są nanoszone na wykres gramów. Nad wykresem znajduje się selektor `<select>` z opcjami „Wszystkie ule” oraz poszczególnymi ulami pasieki.
4. **Tag `pylek` i widoczność szybkiej akcji (4A):** Nowy tag ma klucz `pylek`, etykietę PL „Pyłek” / EN „Pollen” i kolor fioletowy (limit tagów na notatce zwiększony z 6 do 7). Przycisk szybkiej akcji „Pobrano pyłek” w sekcji „Szybka notatka” jest widoczny wyłącznie dla uli z ustawionym poławiaczem (`pollenTrap /= "brak"`).
