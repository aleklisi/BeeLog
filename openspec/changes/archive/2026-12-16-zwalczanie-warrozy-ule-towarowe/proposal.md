# Propozycja: Zwalczanie warrozy w ulu towarowym

## Cel
Dodanie w karcie ula towarowego nowej zakładki **„Zwalczanie Warrozy”** z formularzem **„Zabieg”** umożliwiającym rejestrowanie zabiegów leczenia warrozy jako notatek ula z przypiętym tagiem `leczenie`. Zmiana dostarcza również ustrukturyzowanych danych zabiegów (jednodniowych i okresowych), które odblokowują specyfikację `skutecznosc-leczenia-warrozy`.

## Zakres zmian
1. **Nowa zakładka „Zwalczanie Warrozy” w karcie ula towarowego:**
   - Dodanie zakładki `Zwalczanie Warrozy` do paska zakładek w `Hive/DetailTabs.elm` oraz `Views/HiveDetail.elm`.
   - Uliki weselne i trutowiska pozostają bez zmian (zakładki dotyczą wyłącznie uli towarowych).
2. **Formularz „Zabieg” w zakładce „Zwalczanie Warrozy”:**
   - Wybór rodzaju zabiegu z 4 opcji:
     - `a)` **Odymianie Apiwarolem** — pola: data zabiegu.
     - `b)` **Sublimacja kwasu szczawiowego** — pola: data zabiegu, ilość użytego środka (w `g`).
     - `c)` **Odparowywanie kwasu mrówkowego** — pola: data od zabiegu, data do zabiegu, ilość użytego środka (w `ml`).
     - `d)` **Zastosowanie pasków** — pola: data od zabiegu, data do zabiegu.
   - Dynamiczne wyświetlanie wyłącznie pól wymaganych dla wybranego zabiegu oraz walidacja poprawności danych przed zapisem.
3. **Zapis zabiegu jako notatki z tagiem `leczenie`:**
   - Zapis formularza tworzy notatkę w podkolekcji `hives/{hiveId}/notes` z automatycznie przypiętym predefiniowanym tagiem `leczenie` (`Notes/Tags.elm`), czytelnym opisem rodzaju zabiegu, dat/zakresu dat oraz ewentualnej ilości środka.
   - Ustrukturyzowany zapis (marker / pole pomocnicze) umożliwia odfiltrowanie notatek leczenia oraz odczyt przez przyszłą funkcję `skutecznosc-leczenia-warrozy`.
4. **Odnotowanie wyjęcia pasków i alert To-Do `(!)`:**
   - Na karcie zabiegu „Zastosowanie pasków” w zakładce „Zwalczanie Warrozy” (dopóki nie oznaczono wyjęcia) dostępny jest przycisk jednego kliknięcia **„Odnotuj wyjęcie pasków”**, który zapisuje `stripsRemoved = true` oraz `stripsRemovedDate = currentDate` na tym samym dokumencie notatki i dopisuje datę wyjęcia do treści.
   - Jeśli `currentDate > dataDo` i paski nie zostały wyjęte, w widoku „Do zrobienia” (`Todo.HiveRules`) oraz na karcie ula w pasiece towarowej wyświetlany jest krytyczny alert `(!)`.
5. **Historia zabiegów i i18n (PL/EN):**
   - Etykiety PL i EN w `I18n/HiveDetail.elm` (oraz powiązanych modułach).
   - Obsługa trybu jasnego i ciemnego (`dark:`) oraz widoku mobilnego.

## Poza zakresem
- Automatyczne wyliczanie skuteczności leczenia i rysowanie zabiegów na wykresie warrozy (zakres osobnej, zablokowanej zmiany `skutecznosc-leczenia-warrozy`).
- Masowe rejestrowanie zabiegu dla całej pasieki naraz.
- Alerty/przypomnienia o zdjęciu pasków lub zakończeniu odparowywania.
- Uliki weselne i trutowiska.

## Decisions
1. **Widoczność i pozycja zakładki „Zwalczanie Warrozy” (1A):** Zakładka „Zwalczanie Warrozy” (EN: „Varroa Treatment”) jest widoczna **zawsze** w każdym ulu towarowym (bez dodatkowych przełączników w Ustawieniach), w kolejności: `Stan ula i notatki`, `Matka`, `Ramka pracy`*, `Monitorowanie warrozy`*, `Zwalczanie Warrozy`, `Ocena`*, `Poławianie pyłku`*, `Ustawienia` (*zakładki warunkowe). Uliki weselne nie mają tej zakładki.
2. **Lista historii w zakładce i format strukturalny notatki (2A):** Pod formularzem „Zabieg” wyświetlana jest odfiltrowana lista zapisanych notatek leczenia (z użyciem `specialNotesFieldByKind`, pole pomocnicze `varroaTreatment == true` z fallbackiem po markerze/tagu `leczenie`). Notatka zapisywana w `hives/{hiveId}/notes` zawiera czytelny opis zabiegu, stały marker strukturalny `[BeeLog leczenie v1]` (z typem zabiegu, datą albo zakresem `od`–`do` oraz opcjonalną ilością środka) i automatycznie przypięty tag `leczenie` — co dostarcza stabilny kontrakt danych dla `skutecznosc-leczenia-warrozy`.
3. **Walidacja dat i ilości środka (3A):** Formularz wymaga poprawnych dat (`YYYY-MM-DD`, domyślnie podpowiadana dzisiejsza data w polu daty początkowej; dla `c` i `d` wymagane `data do >= data od`), dopuszcza daty z przyszłości (np. planowane zdjęcie pasków) oraz wymaga ilości środka (`g` / `ml`) ściśle większej od zera (`> 0`) z obsługą separatora `.` i `,`.
4. **Odnotowanie wyjęcia pasków i alert To-Do (4A):** Każda notatka zabiegu „Zastosowanie pasków” bez oznaczonego wyjęcia wyświetla w zakładce „Zwalczanie Warrozy” przycisk jednego kliknięcia „Odnotuj wyjęcie pasków”, który zapisuje `stripsRemoved: true` i `stripsRemovedDate: currentDate` bezpośrednio na dokumencie tej notatki oraz aktualizuje jej treść o datę wyjęcia. Dopóki paski nie są wyjęte i `currentDate > dataDo`, `Todo.HiveRules` generuje krytyczny alert `(!)` w widoku „Do zrobienia” i na karcie ula.
