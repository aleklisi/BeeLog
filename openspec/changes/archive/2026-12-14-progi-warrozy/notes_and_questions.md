# Notes and questions

## Fakty ustalone w kodzie (AI-resolvable)

- Sekcja „Monitorowanie warrozy” w Ustawieniach istnieje jako niezależnie zwijana `SectionMonitorowanieWarrozy` renderowana po sekcji pasieczysk towarowych; przełącznik globalny jest w `frontend/src/Views/Settings.elm`, a testid `settings-section-warroza` i `varroa-monitoring-toggle`. Źródło: `frontend/src/Views/Settings.elm`, `openspec/specs/settings-and-user/spec.md` (wymaganie „Varroa monitoring global toggle”).
- Ustawienia użytkownika są zapisywane portem `jsSaveUserSettings` i odczytywane przez `userSettingsReceived`; rekord portu jest płaski, więc nowe pole trzeba dodać w `Ports.elm`, `ModelSync.elm`, `frontend/src/js/settings.mjs` i dekoderze. Źródło: `frontend/src/Ports.elm`, `frontend/src/ModelSync.elm`, `frontend/src/js/settings.mjs`, `frontend/src/Types/Decoders.elm`.
- Metoda pomiaru jest wspólna dla pasieki (`apiaries/{id}.varroaMonitoringMethod`, wartości `osyp`/`na100pszczol`), a wykres ma jedną jednostkę (`szt./dzień` albo `%`). Źródło: `openspec/specs/varroa-monitoring/spec.md` („One measurement method per commercial apiary”), `frontend/src/Types/Core.elm`, `frontend/src/Types/Decoders.elm`.
- Wykres (`frontend/src/Varroa/Chart.elm`) liczy `yMax` wyłącznie z pomiarów (`niceCeil`), rysuje serie, trendy, pasmo 3–4 tyg. i legendę linii; progi nie istnieją w modelu. Źródło: `frontend/src/Varroa/Chart.elm` (funkcja `chartView`, `lineLegendEl`).
- Domyślny zakres dat wykresu to 1 marca – 30 listopada bieżącego roku (`defaultVarroaDateRange`), ale użytkownik może go rozszerzyć; dlatego linia progów musi działać także poza sezonem (styczeń–luty, grudzień). Źródło: `frontend/src/Types/Helpers.elm`, `openspec/specs/varroa-monitoring/spec.md` („Chart date range filter”).

## Decyzje (potwierdzone)

1. **Globalne progi per użytkownik** w `users/{uid}.varroaThresholds`, wspólne dla wszystkich pasieczysk; edycja w Ustawieniach bez wyboru pasieki. (Grill me, pytanie 1 → odpowiedź A)
2. **Dwa poziomy progów na metodę i miesiąc**: bezpieczny i alarmowy; 9 miesięcy × 2 metody × 2 poziomy = 36 wartości. (Grill me, pytanie 4 → odpowiedź B)
3. **Na wykresie tylko metoda bieżącej pasieki**: linie progów i trzy strefy; brak rysowania obu metod jednocześnie z powodu jednej jednostki osi Y. (Grill me, pytanie 3 → odpowiedź A)
4. **Szkic + „Zapisz progi”**: jeden zapis Firestore, walidacja całej tabeli; odrzucono zapis natychmiastowy 36 pól. (Grill me, pytanie 5 → odpowiedź A)
5. **Wartości domyślne** pochodzą z wytycznych użytkownika (wiosna <1% / osyp 0–0,5; czerwiec–lipiec 2–3% / osyp 2–3; sierpień 2–3% / osyp 2–3; jesień <1% / osyp 0–0,5). Marzec i listopad są ekstrapolacją sąsiednich okresów. Tabela w `spec.md` i `design.md`.
6. **Dwie zwijane tabele w sekcji warrozy** (osyp, test pudrowy), domyślnie zwinięte, po trzy kolumny: „Miesiąc”, „Poziom bezpieczny”, „Poziom alarmowy”. (uzupełnienie użytkownika w trakcie sesji)
7. **Kolory stref na wykresie**: jasnozielona poniżej progu bezpieczeństwa, żółta między progami, czerwona powyżej progu alarmowego. (uzupełnienie użytkownika w trakcie sesji)
8. **Linia progów jest linią łamaną**: odcinek miesiąca łączy wartość tego miesiąca z wartością następnego miesiąca; od 1 stycznia do 1 marca obowiązuje wartość marcowa, od 1 listopada do 31 grudnia wartość listopadowa; na granicy lat przeskok do wartości marcowej. (uzupełnienie użytkownika w trakcie sesji)
9. **Legenda wyjaśnia progi i strefy**: próbki linii „Bezpieczny próg porażenia”/„Próg alarmowy” oraz próbki kolorów „Strefa bezpieczna”/„Strefa ostrzegawcza”/„Strefa ryzyka”, plus zdanie w opisie wykresu. (uzupełnienie użytkownika w trakcie sesji)

## Przyjęte interpretacje wymagające potwierdzenia (nieblokujące)

- **Interpolacja kotwiczona na początku miesiąca.** Zapis użytkownika „prog na dany miesiąc to odcinek łączący wartość z tego miesiąca z następnym miesiącem” zinterpretowano jako kotwice 1. dnia miesiąca (III–XI) i linię łamaną między nimi; styczeń–luty = wartość marcowa, grudzień = listopadowa. Właściciel: użytkownik. Wpływ: tylko geometria wykresu i testy; zmiana interpretacji (np. kotwica w połowie miesiąca) to mała korekta. Nie blokuje.
- **Domyślne zwinięcie tabel progów.** Przyjęto stan domyślny „zwinięte”, spójny z sekcjami Ustawień; stan rozwinięcia jest sesyjny. Właściciel: użytkownik. Wpływ: kosmetyka, łatwa zmiana. Nie blokuje.
- **Sekcja nie jest widoczna przy pustych danych wykresu.** Wpisy progów w legendzie pojawiają się tylko wtedy, gdy wykres ma osie (są pomiary). Właściciel: agent; wynika z istniejącego stanu pustego (`emptyStateView`). Nie blokuje.
- **Zakresy walidacji**: test pudrowy `0–100` (%), osyp `0–1000` (szt./dzień). Wartości maksymalne są zabezpieczeniem przed literówkami, nie normą agronomiczną. Właściciel: agent. Nie blokuje.

## Pytania otwarte (nieblokujące)

1. **Weryfikacja agronomiczna wartości domyślnych**, zwłaszcza marca i listopada oraz progu alarmowego 3% w czerwcu–sierpniu. Właściciel: użytkownik / ekspert pszczelarski. Wpływ: tylko wartości startowe; każdą można zmienić w Ustawieniach, więc nie blokuje implementacji ani zdjęcia `#TO_REVIEW` (go nie dodano).
2. **Czy progi mają być kiedyś per pasieka?** Właściciel: produkt/użytkownik. Wpływ: rozszerzenie modelu i UI; obecny wybór (globalnie) świadomie prostszy. Nie blokuje.
3. **Czy przekroczenie progu ma tworzyć powiadomienie/To-Do?** Poza zakresem tej zmiany; wymagałoby nowej reguły To-Do i decyzji o częstotliwości. Nie blokuje.
4. **Czy pokazywać obie metody równocześnie?** Świadomie nie, ze względu na różne jednostki; ewentualna druga oś Y to osobna zmiana. Nie blokuje.

## Ocena obszarów z checklisty Grill me

- **Zachowanie produktu i przepływ:** progi w tej samej sekcji co przełącznik; edycja szkicu i zapis; wykres pokazuje progi bez dodatkowych kroków. Przełączanie metody pasieki zmienia zestaw progów.
- **Model danych i Firestore:** jedno nowe pole zagnieżdżone w `users/{uid}`; brak nowej kolekcji, indeksu i migracji; dekoder tolerancyjny. Reguły bezpieczeństwa bez zmian (właściciel dokumentu).
- **Uprawnienia i bezpieczeństwo:** progi nie są danymi publicznymi; pozostają w dokumencie użytkownika. Brak wpływu na publiczny profil i udostępnianie pasiek.
- **Przypadki brzegowe i stany błędów:** uszkodzone dane → domyślne; `safe > alarm` w danych → wykres bez crasha, UI blokuje zapis; puste/tekstowe/ujemne wartości → błąd; brak pomiarów → stan pusty bez legendy progów; rok przestępny i granica lat → kotwice liczone z kalendarza.
- **Offline/PWA/mobile/dark:** brak nowych listenerów; zapis jednym `setDoc` (merge). Tabele przewijane tylko w obrębie kontenera na 375 px; strefy i linie mają warianty ciemne; wszystkie teksty PL/EN.
- **Wydajność i koszt:** 36 wartości w jednym dokumencie, jeden zapis na „Zapisz progi”; brak dodatkowych odczytów Firestore (progi przychodzą z już subskrybowanymi ustawieniami użytkownika). Rysowanie progów to kilka ścieżek SVG, bez wpływu na liczbę pomiarów.
- **Testy i kryteria akceptacji:** scenariusze w dwóch delta-specach; testy Elm dla modelu/walidacji/geometrii i E2E dla Ustawień oraz wykresu; `make test_openspec` w strict.

## Ryzyka

- **Niespójność z istniejącym `yMax`:** próg alarmowy może być wyższy od wszystkich pomiarów; bez uwzględnienia progów w `yMax` linie zostałyby przycięte. Ujęte w wymaganiu i testach.
- **Mylenie progów z pomiarami:** mogłoby zaburzyć trendy i legendę uli; wymaganie wprost zabrania włączania progów do serii, tabeli i `ignoredCount`.
- **Wiele zapisów ustawień:** rozwiązane szkicem i jednym zapisem; trzeba pilnować, żeby `ModelSync.saveSettings` wysyłał zapisane progi, a nie tekst szkicu (zadanie 1.4).
- **Rozjazd specyfikacji z kodem:** sekcja warrozy w Ustawieniach jest częścią niezacommitowanej pracy w drzewie roboczym; implementacja progów musi wejść na jej wierzch, a po merge zsynchronizować delty do `openspec/specs/`.
