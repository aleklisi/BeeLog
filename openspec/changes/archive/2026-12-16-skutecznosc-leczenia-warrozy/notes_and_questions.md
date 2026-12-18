# Notes and questions

## Przegląd Grill me (2026-12-16, po wdrożeniu zabiegów leczenia warrozy)

### Status
- **ODBLOKOWANA i ZAIMPLEMENTOWANA** — zmiana `zwalczanie-warrozy-ule-towarowe` została zaimplementowana i zarchiwizowana (`2026-12-16`), więc dostarcza kontrakt danych zabiegów wymagany przez tę zmianę.
- Znacznik `#TO_REVIEW` w `spec.md` został zdjęty; wszystkie pytania blokujące z przeglądu 2026-12-15 są rozstrzygnięte poniżej.

### Zweryfikowane fakty z repozytorium (AI-resolvable)
1. Zabiegi leczenia są zapisywane jako notatki w `hives/{hiveId}/notes` z markerem `[BeeLog leczenie v1]`, tagiem `leczenie` i polem pomocniczym `varroaTreatment == true`; zapisuje je formularz zakładki „Zwalczanie Warrozy” (`Varroa/TreatmentForm.elm`, `jsSaveVarroaTreatment`).
2. Notatka zabiegu zawiera `[TYP]` (`apiwarol`, `oxalic_acid`, `formic_acid`, `strips`), datę jednodniową `[DATA]` albo zakres `[DATA-OD]`/`[DATA-DO]` oraz opcjonalnie `[ILOSC]`; parser `Varroa.TreatmentForm.parseNote` obsługuje też historyczne etykiety `[ZABIEG]`.
3. Notatki zabiegów pasieki są ładowane przez `jsLoadVarroaTreatments` i scalane do `model.notesByHive` (raz na pasiekę w sesji, m.in. przy wejściu na listę uli i w To-Do); zapis nowego zabiegu odświeża notatki ula, więc `notesByHive` jest aktualne.
4. Pomiary warrozy to notatki `[BeeLog warroza v1]` (`Varroa.Measurement.parseNote`) z metodą `osyp` albo `na100pszczol`, datą i wynikiem.
5. Wykres warrozy (`Varroa/Chart.elm`) rysuje serie per ul, trendy, progi i legendę, filtruje zakresem `Od`–`Do` i filtrem wybranego ula z legendy; kolory i teksty obsługują tryb jasny/ciemny oraz PL/EN.

### Decyzje (potwierdzone)
1. **Kontrakt danych zabiegu:** zabiegi pochodzą z notatek `[BeeLog leczenie v1]` w `hives/{hiveId}/notes`, parsowanych przez `Varroa.TreatmentForm.parseNote`; zakres jest per ul, bez nowej kolekcji, indeksów i zmian `firestore.rules`.
2. **Granice pomiarów przed/po:** pomiar „przed” musi mieć datę ściśle wcześniejszą niż data rozpoczęcia zabiegu (`<`), a pomiar „po” ściśle późniejszą niż data zakończenia zabiegu (`>`). Pomiary w dniu rozpoczęcia/zakończenia oraz w trakcie trwania zabiegu wielodniowego nie są używane do wyliczenia skuteczności.
3. **Dobór metody i pary:** dla każdej metody (`osyp`, `na100pszczol`) osobno szukany jest najbliższy pomiar przed i po zabiegu. Para jest ważna tylko w obrębie tej samej metody; jeśli istnieją ważne pary dla obu metod, wybierana jest para o najmniejszej łącznej odległości czasowej od zabiegu (przy remisie `osyp`). Gdy brak ważnej pary, komunikat rozróżnia brak pomiaru przed/po, brak pary tej samej metody i pomiar przed równy `0`.
4. **Prezentacja na wykresie:** w widoku „Wszystkie” widoczne są zabiegi wszystkich uli pasieki (z nazwą ula, rodzajem zabiegu i datami w atrybucie `title`), a wybór ula w legendzie filtruje też zabiegi do tego ula. Zabieg jednodniowy to pionowy znacznik (linia przerywana + punkt u góry), zabieg okresowy to wyróżniony przedział od daty rozpoczęcia do zakończenia; oba mają wpisy w legendzie i osobny kolor w trybie jasnym/ciemnym. Zabiegi poza zakresem `Od`–`Do` nie są rysowane, a zakresy przecinające oś są przycinane do widocznego przedziału.
5. **Skuteczność w karcie ula:** wiersze per zabieg w zakładce „Monitorowanie warrozy” pokazują typ, datę/daty, pomiary przed i po oraz wynik procentowy; nie ma ręcznego formularza dwóch pomiarów.

### Otwarte pytania (rozstrzygnięte)
1. **Kontrakt danych zabiegu (BLOKUJĄCE):** rozstrzygnięte — notatki `[BeeLog leczenie v1]` w `hives/{hiveId}/notes`, parser `Varroa.TreatmentForm.parseNote` (zob. decyzja 1).
2. **Granice dat pomiarów przed/po oraz pomiary w trakcie pasków (BLOKUJĄCE):** rozstrzygnięte — ściśle `< dataFrom` i `> dataTo`, pomiary w trakcie zabiegu pomijane (zob. decyzja 2).
3. **Dobór metody przy istnieniu par w obu metodach (NIEBLOKUJĄCE):** rozstrzygnięte — para o najmniejszej łącznej odległości czasowej, remis na korzyść `osyp` (zob. decyzja 3).
4. **Prezentacja zabiegów na wykresie dla „Wszystkich uli” vs jednego ula (BLOKUJĄCE):** rozstrzygnięte — wszystkie zabiegi z etykietą ula w `title`, filtrowane przy wyborze ula; jednodniowe jako znacznik, okresowe jako przedział, z legendą i trybem jasnym/ciemnym (zob. decyzja 4).

### Zakres obszarów z checklisty Grill me
- **Zachowanie produktu i UX:** zweryfikowane — brak formularza 2 pomiarów, lista zabiegów z automatyczną skutecznością, znaczniki i legenda zabiegów na wykresie.
- **Model danych i Firestore / Uprawnienia:** bez nowych kolekcji, indeksów i zmian reguł; źródłem pozostają notatki ula.
- **Przypadki brzegowe:** brak pary, różne metody, `before == 0`, pomiar w dniu zabiegu/w trakcie, zabiegi poza zakresem `Od`–`Do`, historyczne notatki `[LECZENIE]`.
- **Offline, PWA, mobile, dark mode, wydajność:** wykres renderuje znaczniki w SVG w już istniejącym widoku (bez nowych zapytań do Firestore poza dotychczasowym `jsLoadVarroaTreatments`), kolory rozróżniają tryb jasny/ciemny, a etykiety mają tłumaczenia PL/EN; działa w dotychczasowym responsywnym układzie SVG.
