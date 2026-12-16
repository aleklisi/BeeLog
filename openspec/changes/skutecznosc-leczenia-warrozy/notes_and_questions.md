# Notes and questions

## Przegląd Grill me (2026-12-15)

### Status
- **ZABLOKOWANA** — na etapie przeglądu Grill me ustalono, że implementacja skuteczności leczenia opartej na zabiegach jest zablokowana przez brak zaimplementowanego odnotowywania zabiegów leczenia warrozy. Użytkownik zdefiniuje odnotowywanie zabiegów w osobnej specyfikacji OpenSpec.
- Znacznik `#TO_REVIEW` w `spec.md` pozostaje aktywny do czasu zdefiniowania specyfikacji zabiegów i rozstrzygnięcia poniższych pytań otwartych.

### Zweryfikowane fakty z repozytorium (AI-resolvable)
1. W `frontend/src/Views/VarroaPanel.elm`, `frontend/src/Varroa/Treatment.elm` i `frontend/src/Update/Varroa.elm` istnieje obecnie wdrożenie v1 z dwoma osobnymi formularzami (`Pomiar przed zabiegiem` i `Pomiar po zabiegu`), zapisującymi notatki `[BeeLog warroza v1]` z linią `[LECZENIE] przed|po`.
2. Zwykłe pomiary warrozy są zapisywane w `hives/{hiveId}/notes` jako notatki `[BeeLog warroza v1]` (`varroaMeasurement == true`) z metodą `osyp` (`[DATA-WYJECIA]`) lub `na100pszczol` (`[DATA]`) i wynikiem `[WYNIK]`.
3. W repozytorium nie ma obecnie żadnej struktury danych ani formularza rejestrującego sam zabieg leczenia (istnieje wyłącznie ogólny tag notatki `"leczenie"` w `frontend/src/Notes/Tags.elm`).
4. Wykres w `frontend/src/Varroa/Chart.elm` (`openspec/specs/varroa-monitoring/spec.md`) obsługuje obecnie dwie metody (`osyp`, `na100pszczol`), serie per ul, trendy wykładnicze, pasmo 3–4 tyg., progi miesięczne oraz filtr zakresu dat `Od`–`Do`.

### Decyzje (potwierdzone)
1. **Usunięcie formularza 2 pomiarów:** należy usunąć formularz na 2 pomiary (przed i po leczeniu) i zastąpić go użyciem istniejących pomiarów warrozy najbliższych przed i po zabiegu.
2. **Zabiegi jednodniowe i okresowe:** logika musi uwzględniać zarówno zabiegi wykonane danego dnia (np. sublimacja), jak i zabiegi trwające przez pewien czas (np. paski od–do).
3. **Zgodność metody:** pomiar warrozy przed i po zabiegu musi być wykonany tą samą metodą i być najbliższym pomiarem do danego zabiegu.
4. **Wykres warrozy:** zabiegi mają być zaznaczone na wykresie monitorowania warrozy.
5. **Blokada zależnością:** realizacja jest zablokowana do czasu utworzenia i zaimplementowania osobnej specyfikacji odnotowywania zabiegów leczenia warrozy (decyzja użytkownika z 2026-12-15).

### Otwarte pytania (do rozstrzygnięcia po zdefiniowaniu specyfikacji zabiegów)
1. **Kontrakt danych zabiegu (BLOKUJĄCE):** skąd pochodzą zabiegi (notatki ula vs osobna kolekcja, pola daty/zakresu, nazwa zabiegu, zakres per ul vs per pasieka)?
   - *Właściciel:* użytkownik (osobna specyfikacja zabiegów).
   - *Wpływ:* model danych w `Varroa/Treatment.elm`, pobieranie danych dla wykresu w `Update/Varroa.elm`.
   - *Blokuje `#TO_REVIEW`:* Tak.
2. **Granice dat pomiarów przed/po oraz pomiary w trakcie pasków (BLOKUJĄCE):** czy pomiar dokładnie w dniu rozpoczęcia/zakończenia zabiegu liczy się jako „przed”/„po” (`<=` / `>=`), czy wymagane są daty ściśle przed/po (`<` / `>`), oraz jak traktować pomiary wykonane w trakcie trwania zabiegu wielodniowego?
   - *Właściciel:* użytkownik + przegląd Grill me po specu zabiegów.
   - *Wpływ:* funkcja parowania w `Varroa/Treatment.elm`.
   - *Blokuje `#TO_REVIEW`:* Tak.
3. **Dobór metody przy istnieniu par w obu metodach (NIEBLOKUJĄCE):** jeśli ul ma ważne pary pomiarów przed/po zarówno dla `osyp`, jak i `na100pszczol`, którą metodę preferować w karcie ula (bieżącą metodę pasieki czy parę o mniejszej odległości czasowej)?
   - *Właściciel:* przegląd Grill me po specu zabiegów.
   - *Wpływ:* wyświetlanie wyniku skuteczności w `VarroaPanel.elm`.
   - *Blokuje `#TO_REVIEW`:* Nie.
4. **Prezentacja zabiegów na wykresie dla „Wszystkich uli” vs jednego ula (BLOKUJĄCE):** jak zaznaczać zabiegi na wykresie pasieki, gdy poszczególne ule mają zabiegi w różnych terminach (np. tylko dla wybranego ula w legendzie vs dla wszystkich uli z kolorem/etykietą w dymku)?
   - *Właściciel:* użytkownik + przegląd Grill me po specu zabiegów.
   - *Wpływ:* renderowanie SVG i legenda w `Varroa/Chart.elm`.
   - *Blokuje `#TO_REVIEW`:* Tak.

### Zakres obszarów z checklisty Grill me (ocena wstępna)
- **Zachowanie produktu i UX:** zarysowane w `spec.md`; wymaga doprecyzowania po specu zabiegów.
- **Model danych i Firestore / Uprawnienia:** zależne od osobnej specyfikacji zabiegów.
- **Przypadki brzegowe:** ujęte (brak pary, różne metody, `before == 0`, zabiegi poza zakresem `Od`–`Do`, historyczne notatki `[LECZENIE]`).
- **Offline, PWA, mobile, dark mode, wydajność:** do weryfikacji po zdefiniowaniu specyfikacji zabiegów i ostatecznego UI wykresu.
