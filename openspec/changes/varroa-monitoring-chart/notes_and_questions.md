# Notatki i pytania — monitorowanie warrozy w pasiece towarowej

## Decyzje (potwierdzone)

1. **Dwa poziomy włączania:** globalne `enableVarroaMonitoring` w Ustawieniach oraz per-ul `varroaMonitoringEnabled`. Oba domyślnie `false`; brak pola w starszych danych oznacza `false`.
2. **Zakładka warunkowa:** podwidok „Monitorowanie warrozy” jest widoczny w pasiece towarowej tylko przy włączonym ustawieniu globalnym i co najmniej jednym ulu z włączonym monitorowaniem. Po wyłączeniu warunku widok wraca do „Ule”.
3. **Metoda na pasiekę:** `varroaMonitoringMethod` jest polem pasieki towarowej, wspólnym dla wszystkich jej uli. Dwie metody: `osyp` („Naturalny osyp”, „szt./dzień”) i `na100pszczol` („Test pudrowy”, „%”). Domyślnie `osyp`.
4. **Naturalny osyp:** formularz przyjmuje datę włożenia wkładki, datę wyjęcia wkładki i liczbę roztoczy. Data wyjęcia nie może być wcześniejsza, a okres musi mieć co najmniej jeden dzień. Wynik `osyp dzienny = roztocze / dni` jest rysowany na wykresie w dacie wyjęcia wkładki.
5. **Test pudrowy:** formularz przyjmuje datę, liczbę pszczół (300 / 85 ml albo 400 / 100 ml) i liczbę roztoczy. Wynik `ceiling(roztocze * 100 / pszczoly)` jest rysowany na wykresie w podanej dacie.
6. **Tylko notatki:** źródłem danych są wyłącznie notatki w `hives/{hiveId}/notes`. Akcja „Dodaj pomiar warrozy” tworzy zwykłą notatkę ze stałym znacznikiem, surowymi danymi metody i obliczonym wynikiem; nie powstaje nowa kolekcja ani dokument pomiaru.
7. **Tekst notatki jako źródło prawdy:** format `[BeeLog warroza v1]`, `[METODA]`, dane surowe (`[DATA-WSADZENIA]`, `[DATA-WYJECIA]`, `[DNI]`, `[ROZTOCZE]` dla osypu; `[DATA]`, `[PSZCZOLY]`, `[ROZTOCZE]` dla testu pudrowego) oraz `[WYNIK]`. Pomocnicze pola `varroaMeasurement`, `varroaDate`, `varroaMethod`, `varroaResult`, `varroaRaw` służą tylko do zapytania i nie zastępują parsera tekstu.
8. **Miejsce wpisywania:** panel „Dodaj pomiar warrozy” znajduje się w podwidoku monitorowania, nad wykresem. Szczegóły ula zawierają tylko checkbox monitorowania w istniejącej sekcji „Ustawienia”.
9. **Wykres:** jeden wykres z datami na osi X i obliczonymi wynikami na osi Y, osobny kolor i punkty dla każdego ula oraz osobna wykładnicza linia trendu.
10. **Trend:** regresja liniowa `ln(wynik)` względem dni dla dodatnich wyników. Etykieta podaje wyliczony czas podwojenia; przy mniej niż dwóch dodatnich punktach nie ma dopasowanej linii. Zera pozostają widoczne jako punkty, ale są wyłączone z dopasowania.
11. **Pasmo 3–4 tygodni:** po wybraniu jednego ula widoczne jest pasmo między podwojeniem co 21 dni i co 28 dni, zakotwiczone w pierwszym dodatnim pomiarze. W widoku wszystkich uli pasmo jest ukryte.
12. **Legenda:** tylko nazwy uli i próbki kolorów. Kliknięcie nazwy filtruje wykres do jednego ula; ponowne kliknięcie lub „Wszystkie” przywraca wszystkie serie. Wybór resetuje się przy zmianie pasieki.
13. **Zmiana metody:** stare notatki pozostają, ale pomiary innej metody są pomijane i liczone w ostrzeżeniu. Brak automatycznej konwersji jednostek.
14. **Brak nowych kolekcji, reguł i indeksów:** nowe pola są w istniejących dokumentach i notatkach; obowiązują istniejące reguły właściciela.
15. **Poza zakresem:** ule weselne, alerty progowe, rekomendacje leczenia, eksport CSV i ręczne wpisywanie znacznika w dowolnej notatce.
16. **Uwspólnienie ze starszą propozycją:** `monitorowanie-warrozy-ule-towarowe` wnosiła test pudrowy i naturalny osyp wraz z obliczeniami. Te elementy są włączone do tej zmiany; różnica polega na przypisaniu metody do pasieki i przeniesieniu pomiaru oraz wykresu do podwidoku pasieki. Stara propozycja jest oznaczona jako zastąpiona.

## Rozstrzygnięte pytania (Grill me)

1. **Skąd brać punkty pomiarowe?** Użytkownik wybrał „Tylko z notatek”. Nie tworzymy osobnej kolekcji pomiarów.
2. **Jak użytkownik ma wprowadzać pomiar?** Użytkownik wybrał „Przycisk tworzący notatkę”. Formularz w podwidoku zapisuje zwykłą notatkę ze znacznikiem.
3. **Jak wyznaczyć trend?** Użytkownik wybrał „Regresja + pasmo 3–4 tyg.”. Trend jest dopasowaniem wykładniczym, a pasmo 3–4 tygodni jest odniesieniem dla wybranego ula.
4. **Jaka jest jednostka?** Użytkownik odpowiedział, że sposób reprezentacji zależy od metody. Przyjęto dwie metody z jasnymi jednostkami: osyp (szt./dzień) i roztocze na 100 pszczół (%).
5. **Jaki zasięg przełącznika?** Użytkownik wybrał „Globalnie + per ul”. Globalne ustawienie ukrywa funkcję, flaga ula decyduje o udziale w wykresie.
6. **Gdzie przypisać metodę?** Po doprecyzowaniu użytkownik wybrał „Jedna metoda na całą pasiekę”, a nie metodę per ul. Dzięki temu oś Y ma jedną jednostkę.
7. **Jaki zestaw metod?** Użytkownik wybrał „Dwie metody”, a przy uwspólnieniu ze starszą propozycją doprecyzowano je jako „Naturalny osyp” i „Test pudrowy”.
8. **Jak obsłużyć wiele metod w jednej pasiece?** Ponieważ metoda jest per pasieka, problem nie występuje; zmiana metody powoduje pominięcie starych pomiarów z licznikiem.
9. **Czy przenieść do tej zmiany metody ze starszej propozycji?** Tak. Użytkownik poprosił o uwspólnienie obu specyfikacji, więc test pudrowy i naturalny osyp wraz z obliczeniami są częścią tej zmiany; stara propozycja jest oznaczona jako zastąpiona.

## Fakty ustalone z kodu (AI-resolvable)

- `UserSettings` i `Model` są w `frontend/src/Types/Core.elm`; `decodeUserSettings` w `frontend/src/Types/Decoders.elm` używa `optionalSetting`, więc nowe pole można dodać bez migracji.
- `Hive` i `Apiary` są dekodowane w `frontend/src/Types/Decoders.elm` przez `decodeHives` i `decodeApiaries`; brakujące pola można uzupełnić domyślnymi wartościami.
- Ustawienia są zapisywane przez `jsSaveUserSettings` w `frontend/src/Main.elm` i `frontend/src/index.js`; port ma płaski rekord, więc dodanie pola wymaga aktualizacji obu stron.
- Pola ula są aktualizowane przez `UpdateHiveField` i `jsUpdateHive` (`frontend/src/Main.elm`, `frontend/src/index.js`). Dla booleanów istnieje już wzorzec `hasSuper` i `breedingEvaluationEnabled` w innych zmianach.
- Notatki są w `hives/{hiveId}/notes`; `jsSaveNote` zapisuje `text`, `authorId`, `authorEmail`, `apiaryId`, `adminId`, `timestamp`. Nowy port pomiaru może dopisać własne pola do tego samego dokumentu.
- `firestore.rules` pozwala właścicielowi pasieki na odczyt i zapis `hives/{hiveId}` oraz wildcard podkolekcji, więc notatki pomiarowe nie wymagają nowych reguł.
- Widok uli pasieki towarowej jest w `frontend/src/Views/PasieczyskoTowarowe.elm` (`hiveListView`), a nie w `ApiaryList.elm`; `ApiaryList.elm` pokazuje karty pasiek.
- Podwidoki hodowli matek są w `frontend/src/Views/QueenRearing.elm` i używają `QueenRearingSubView` oraz przycisków `qr-view-*`; to wzorzec dla nowego przełącznika.
- W projekcie nie ma biblioteki wykresów ani modułu SVG; wykres trzeba zbudować na `Svg` z Elm core.
- Lista uli jest paginowana (`hivesHasMore`), więc port wykresu musi pobrać wszystkie ule pasieki zapytaniem, a nie korzystać tylko z `model.hives`.
- Istniejąca zmiana `commercial-hive-breeding-evaluation` używa notatek do oceny hodowlanej i ma pytanie Q21 o Varroa. To inny mechanizm i inny znacznik; nie należy go parsować jako pomiaru warrozy.

## Otwarte pytania

Brak pytań blokujących implementację nowej zmiany. Poniższe kwestie są świadomie odłożone:

1. **Co dalej ze starszą zmianą `monitorowanie-warrozy-ule-towarowe`?** Jej metody i obliczenia zostały uwspólnione, a propozycja jest oznaczona jako zastąpiona. Pozostaje decyzja, czy przy implementacji zarchiwizować ją formalnie (`openspec archive`), czy usunąć katalog. Właściciel: użytkownik. Wpływ: porządek w `openspec/changes/`; nie wpływa na zakres nowej zmiany.
2. **Czy dodać kolejne metody (test alkoholu, czerw, itp.)?** Poza zakresem; obecny model można rozszerzyć później. Właściciel: produkt. Wpływ: nowe jednostki i etykiety. Nie blokuje.
3. **Czy dodać progi alertów lub rekomendacje leczenia?** Poza zakresem; wymaga decyzji produktowej i wiedzy weterynaryjnej. Właściciel: produkt. Wpływ: nowe reguły i UI. Nie blokuje.
4. **Czy dodać eksport CSV pomiarów?** Poza zakresem; notatki można już przeglądać. Właściciel: produkt. Wpływ: dodatkowy generator i testy. Nie blokuje.
5. **Czy `skutecznosc-leczenia-warrozy` ma korzystać z tych samych notatek?** Ta zmiana zakłada zakładkę „Monitorowanie warrozy” w karcie ula i dwa pomiary przed/po zabiegu. Nasz projekt przenosi pomiar do podwidoku pasieki, a w karcie ula zostawia checkbox. Przy implementacji warto ponownie użyć formatu `[BeeLog warroza v1]`, ale to osobna decyzja. Właściciel: produkt. Wpływ: ewentualne dopasowanie UI i parsera. Nie blokuje tej zmiany.

## Pominięte obszary checklisty i uzasadnienie

- **Offline/PWA:** funkcja korzysta z istniejącego zapisu notatek i ustawień; nie dodaje własnego cache offline ani listenerów. Brak dodatkowych wymagań.
- **Wydajność i koszt odczytów:** odczyt jest jednorazowy, cache'owany per pasieka i ograniczony zapytaniem `varroaMeasurement == true`; nie ma realtime listenera. Koszt rośnie z liczbą monitorowanych uli i jest opisany w `design.md`.
- **Uprawnienia i bezpieczeństwo:** brak nowych kolekcji i publicznego dostępu; obowiązują istniejące reguły właściciela pasieki. Testy reguł potwierdzają brak rozszerzenia.
- **Przypadki brzegowe:** ujęto brak danych, jeden punkt, zera, zmianę metody, pominięte pomiary, uszkodzoną notatkę, błędną datę, wartość ujemną, wyłączenie flag i zmianę pasieki.
- **Tryb ciemny i mobile:** ujęte w wymaganiach i testach E2E; wykres ma skalować się bez poziomego przewijania.
- **Testy i kryteria akceptacji:** ujęte w `tasks.md` i scenariuszach `spec.md`.

## Uwagi implementacyjne

- **Daty:** użyć `Types.Helpers.parseDate` i `dateToDays`; nie dodawać nowej zależności do obsługi dat.
- **Format liczb:** parser akceptuje kropkę i przecinek, a zapisuje kropkę; formatowanie osi i etykiet powinno używać lokalizacji PL/EN.
- **Kolory:** stała paleta przypisana do kolejności uli; nie losować kolorów przy każdym renderze.
- **Wykres:** rysować trend tylko w zakresie danych; nie ekstrapolować poza ostatni pomiar.
- **Cache:** klucz `apiaryId`; unieważniać po zapisie pomiaru i po zmianie metody pasieki.
- **E2E:** nowe porty muszą mieć gałęzie `window.__E2E__`, inaczej testy nie zobaczą notatek pomiarowych.
- **Testy jednostkowe:** parser, walidacja, trend, pasmo, skale i przypisanie kolorów powinny być czystymi funkcjami w osobnym module.
- **Brak migracji:** stare dane dekodują się jako `false` i `osyp`.

## Definition of done (Grill me)

- Każde wymaganie ma co najmniej jeden scenariusz `#### Scenario:` z WHEN/THEN — tak.
- Brak sprzeczności z istniejącymi specyfikacjami; nowe wymagania dla `settings-and-user` i `ui-ux-commercial-hive-list` są dodane, a stara zmiana jest jawnie oznaczona jako zastąpiona — tak.
- Wszystkie pytania rozstrzygnięte lub jawnie odłożone z właścicielem, wpływem i statusem blokady — tak.
- Każdy pominięty obszar checklisty ma uzasadnienie — tak.
- `openspec validate varroa-monitoring-chart --type change --strict` przechodzi — tak. Pełne `make test_openspec` przechodzi po uzupełnieniu zmiany `commercial-hive-note-tagging`.
- `#TO_REVIEW` nie jest dodawany; specyfikacja jest gotowa po zielonej walidacji.
