# Tasks

## 1. Model danych i ustawienia

- [ ] 1.1 Dodać `enableVarroaMonitoring` do `UserSettings`, `varroaMonitoringMethod` do `Apiary` i `varroaMonitoringEnabled` do `Hive` w `frontend/src/Types/Core.elm`; uzupełnić `frontend/src/Types/Decoders.elm` domyślnymi wartościami `False` i `"osyp"`. Zweryfikować testami dekoderów w `make elm_test`, że stare dane bez pól dekodują się bez błędu.
- [ ] 1.2 Rozszerzyć `jsSaveUserSettings` i zapis ustawień w `frontend/src/index.js` o `enableVarroaMonitoring`, z zachowaniem merge i domyślnej wartości `False`. Zweryfikować testem E2E, że przełącznik zapisuje się po ponownym logowaniu.
- [ ] 1.3 Dodać przełącznik „Włącz monitorowanie warrozy” w sekcji „Pasieczyska towarowe” w `frontend/src/Views/Settings.elm`, nieaktywny przy wyłączonym module towarowym. Zweryfikować `make e2e_test` dla stanu domyślnego, zależności od modułu i persystencji.
- [ ] 1.4 Dodać checkbox „Monitorowanie warrozy” w istniejącej zwijanej sekcji „Ustawienia” w `frontend/src/Views/HiveDetail.elm`, widoczny tylko przy włączonym ustawieniu globalnym i zapisujący `varroaMonitoringEnabled` przez `jsUpdateHive`. Zweryfikować testem E2E widoczność, zapis i ukrycie po wyłączeniu globalnym.
- [ ] 1.5 Dodać select „Metoda pomiaru warrozy” do okna edycji pasieki towarowej w `frontend/src/Main.elm`, rozszerzyć `jsUpdateApiary` i obsługę w `frontend/src/index.js` o `varroaMonitoringMethod`. Zweryfikować testem E2E, że metoda zapisuje się, jest ukryta dla pasieki weselnej, a brak pola oznacza `osyp`.

## 2. Notatka pomiarowa i porty danych

- [ ] 2.1 Utworzyć czysty moduł `frontend/src/Varroa/Measurement.elm` z formatowaniem notatki dla obu metod (`[BeeLog warroza v1]`, `[METODA]`, dane surowe, `[WYNIK]`), parserem tolerującym białe znaki i przecinek dziesiętny, obliczeniem osypu dziennego i zaokrągleniem testu pudrowego oraz walidacją dat i nieujemnych liczb. Zweryfikować testami jednostkowymi round-trip, obliczenia 60/5 = 12, `ceiling(5*100/300) = 2`, `ceiling(7*100/400) = 2`, ignorowanie uszkodzonych notatek i wynik `0`.
- [ ] 2.2 Dodać port `jsSaveVarroaMeasurement` i obsługę w `frontend/src/index.js`: zapis zwykłej notatki w `hives/{hiveId}/notes` z tekstem, `varroaMeasurement: true`, `varroaDate`, `varroaMethod`, `varroaResult`, `varroaRaw` oraz obsługę trybu E2E. Zweryfikować testem E2E, że notatka pojawia się w szczegółach ula, ma poprawny tekst, surowe dane i wynik dla obu metod.
- [ ] 2.3 Dodać port `jsLoadVarroaMeasurements { apiaryId }` i obsługę w `frontend/src/index.js`: pobranie wszystkich uli pasieki, filtr `varroaMonitoringEnabled`, zapytanie notatek po `varroaMeasurement == true`, sortowanie i wysłanie danych do Elma; dodać gałąź E2E czytającą `state.hives` i `state.notes`. Zweryfikować testem integracyjnym/E2E, że zwracane są tylko monitorowane ule i tylko notatki pomiarowe.
- [ ] 2.4 Podłączyć w `frontend/src/Main.elm` komunikaty zapisu i odczytu, cache per `apiaryId`, unieważnianie cache po zapisie oraz stany ładowania i błędu. Zweryfikować `make elm_test` dla reducera i ręcznym scenariuszem: zapis pomiaru odświeża wykres, powrót do tego samego podwidoku nie powtarza odczytu.

## 3. Podwidok i panel pomiaru

- [ ] 3.1 Dodać typ `CommercialHiveSubView` i pole stanu w `Model`, przełącznik „Ule” / „Monitorowanie warrozy” w `frontend/src/Views/PasieczyskoTowarowe.elm` oraz warunki widoczności: pasieka towarowa, globalne włączenie i co najmniej jeden monitorowany ul. Zweryfikować testami E2E widoczność, domyślny podwidok i ukrycie dla pasieki weselnej.
- [ ] 3.2 Dodać reset wyboru i podwidoku przy wejściu do innej pasieki oraz automatyczny powrót do „Ule” po wyłączeniu ostatniego monitorowanego ula lub ustawienia globalnego. Zweryfikować testem E2E przejścia między pasiekami i fallback.
- [ ] 3.3 Dodać panel „Dodaj pomiar warrozy” nad wykresem: select monitorowanych uli, pola zależne od metody (osyp: daty włożenia i wyjęcia wkładki oraz liczba roztoczy; test pudrowy: data, liczba pszczół 300/400 i liczba roztoczy), etykietę metody i jednostki, przycisk zapisu oraz podgląd obliczonego wyniku. Zweryfikować testem E2E, że lista uli jest ograniczona do bieżącej pasieki i flag `True`, a pola przełączają się z metodą.
- [ ] 3.4 Podłączyć walidację panelu zależną od metody (wymagany ul, poprawne daty nie z przyszłości, data wyjęcia nie wcześniejsza niż włożenia i co najmniej jeden dzień, liczba pszczół wybrana, liczby >= 0, przecinek dziesiętny), obsługę błędów przy polach, reset po sukcesie i zachowanie wartości po błędzie zapisu. Zweryfikować `make elm_test` dla walidacji i `make e2e_test` dla obu metod.

## 4. Wykres i trend

- [ ] 4.1 Utworzyć czysty moduł `frontend/src/Varroa/Chart.elm` z funkcjami skali osi X/Y, „ładnego” zakresu Y, palety kolorów, grupowania serii i wyboru widocznych serii. Zweryfikować testami jednostkowymi dla zakresów dat, wartości `0`, jednego punktu i wielu uli.
- [ ] 4.2 Zaimplementować dopasowanie wykładnicze na logarytmach dla dodatnich pomiarów, czas podwojenia, przypadek braku wzrostu i brak dopasowania przy mniej niż dwóch dodatnich punktach. Zweryfikować testami jednostkowymi dla danych rosnących, malejących, z zerami i z jednym punktem.
- [ ] 4.3 Wyrenderować wykres SVG z osiami, siatką, etykietami dat, jednostką metody, punktami per ul i wykładniczymi liniami trendu w zakresie danych. Zweryfikować testem E2E, że wiele uli ma różne kolory i osobne trendy oraz że wykres nie powoduje poziomego przewijania na 375px.
- [ ] 4.4 Dodać pasmo odniesienia 3–4 tygodni dla wybranego ula, zakotwiczone w pierwszym dodatnim pomiarze, oraz ukrycie pasma w widoku wszystkich uli. Zweryfikować testami jednostkowymi geometrii pasma i testem E2E widoczności po wyborze ula.
- [ ] 4.5 Dodać stany: ładowanie, błąd z ponowieniem, brak monitorowanych uli (zakładka ukryta), brak pomiarów (stan pusty) i pominięte pomiary inną metodą z licznikiem. Zweryfikować testami E2E każdy stan oraz `make elm_test` dla liczenia pominiętych pomiarów.

## 5. Legenda, dostępność i i18n

- [ ] 5.1 Dodać legendę pod wykresem zawierającą wyłącznie próbkę koloru i nazwę ula, z nieaktywnymi wpisami dla uli bez danych oraz osobnym podsumowaniem czasu podwojenia. Zweryfikować testem E2E, że legenda nie zawiera wartości liczbowych, a nazwy się zawijają.
- [ ] 5.2 Dodać wybór jednego ula kliknięciem, czyszczenie wyboru ponownym kliknięciem lub pozycją „Wszystkie” oraz reset przy zmianie pasieki. Zweryfikować testem E2E filtrowanie serii, powrót do wszystkich i reset stanu.
- [ ] 5.3 Dodać dostępność: `aria-pressed`/`aria-selected` na przełączniku i legendzie, widoczny fokus, `role="img"` i tekstowy opis wykresu oraz tabelę danych jako alternatywę dla czytników ekranu. Zweryfikować testem E2E nawigacji klawiaturą i obecności opisu.
- [ ] 5.4 Dodać wszystkie teksty PL/EN do `frontend/src/I18n.elm` (nagłówki, etykiety, jednostki, walidacja, stany, legenda, komunikaty) i zapewnić czytelny kontrast w trybie ciemnym. Zweryfikować `make e2e_test` w obu językach i obu motywach oraz brakiem nieprzetłumaczonych literałów.

## 6. Integracja i dokumentacja

- [ ] 6.1 Uruchomić `make elm_test`, `make e2e_test`, `make rules_test` i `make test_openspec`; naprawić wszystkie błędy i potwierdzić zielony wynik.
- [ ] 6.2 Sprawdzić scenariusz end-to-end: włącz globalne monitorowanie, ustaw metodę pasieki, włącz dwa ule, zapisz pomiary naturalnego osypu i testu pudrowego, sprawdź obliczone wyniki, kolory, trendy, pasmo, legendę, zmianę metody i pominięte pomiary.
- [ ] 6.3 Dopisać wpis do `CHANGELOG.md` i zweryfikować, że wcześniejsze wpisy pozostały bez zmian.
- [ ] 6.4 Sprawdzić `README.md` pod kątem funkcji, konfiguracji i poleceń; zaktualizować tylko jeśli zmiana wpływa na widoczne zachowanie lub strukturę, a w przeciwnym razie potwierdzić brak potrzeby zmian.

## Workflow follow-up

- Po akceptacji nowej zmiany zdecydować, czy usunąć, czy zarchiwizować starszą propozycję `monitorowanie-warrozy-ule-towarowe`, aby nie implementować dwóch konkurencyjnych wersji monitorowania warrozy.
- Zarchiwizować `varroa-monitoring-chart` po spełnieniu wymagań przeglądu projektu.
