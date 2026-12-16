# Zadania: Zakładki Karty ula towarowego

## 1. Model, nawigacja i czysta logika zakładek

- [x] 1.1 Dodać typ `HiveDetailTab` (`StateTab | QueenTab | WorkFrameTab | VarroaTab | EvaluationTab | PollenTab | SettingsTab`) oraz pole `hiveDetailTab` w `Model` w `frontend/src/Types/Core.elm`; inicjalizacja `StateTab` w `frontend/src/Main.elm`. Zweryfikować kompilacją przez `make elm_test`.
- [x] 1.2 Dodać `Msg SetHiveDetailTab HiveDetailTab` i obsługę w `Update` analogicznie do `SetQueenRearingSubView` (czysty zapis pola, bez zapisu do Firestore/`localStorage`).
- [x] 1.3 Zresetować `hiveDetailTab` do `StateTab` przy wejściu do `HiveDetailView` w miejscu nawigacji zerującym dziś `expandedHiveSections` (`frontend/src/Navigation.elm`); nie zmieniać resetu ulika.
- [x] 1.4 Zaimplementować czyste funkcje `availableHiveDetailTabs` i `effectiveHiveDetailTab` (kolejność i warunki ze specyfikacji `commercial-hive-detail-tabs`, w tym `pollenTrap /= "brak"` i niepuste): dostępne zakładki, fallback do domyślnej po wyłączeniu aktywnej funkcji.
- [x] 1.5 Zaimplementować predykaty notatek legacy: ramka pracy (`NoteTags.containsTag workFrameTag` lub marker `[BeeLog ramka pracy v1]`), warroza (`VarroaMeasurement.parseNote /= Nothing`), ocena (`Hive.BreedingEvaluation.parseNote /= Nothing`) oraz łączenie list z deduplikacją po `id` i sortowaniem po znaczniku czasu.
- [x] 1.6 Dodać/zaktualizować testy Elm dla 1.4–1.5 (kolejność, warunki globalne/per ul, `pollenTrap`, fallback, legacy bez pola, brak duplikatów); `make elm_test`.

## 2. Pasek zakładek i treść kart ula

- [x] 2.1 Przebudować `hiveDetailView` na cienki dyspozytor: nagłówek, pasek `hive-detail-tabs` z przyciskami `hive-detail-tab-*` (style jak `qr-view-*`, `aria-selected`, ≥44 px, zawijanie na wąskim ekranie) i `case effectiveHiveDetailTab`; tylko aktywna treść jest renderowana.
- [x] 2.2 Wydzielić bez zmiany kontrolek/`data-testid`: zakładkę domyślną (blok per typ ula, `hiveActionsSection`, `actionPopupView`, blok „Notatki” z filtrem tagów i „Pokaż więcej”), zakładkę „Matka” (dawny blok z Ustawień) i zakładkę „Ustawienia”.
- [x] 2.3 W zakładce „Ustawienia” ustawić kolejność: na górze checkboxy funkcji `work-frame-toggle`, `hive-varroa-monitoring-toggle` (tylko globalnie), `hive-breeding-evaluation-toggle` (tylko globalnie), potem „Dane Techniczne” (z `detailHasSuperCheck` przy parametrach leżaka), NFC i select poławiacza; pola matki usunąć z Ustawień.
- [x] 2.4 Zamienić nagłówek sekcji „Akcje” na „Szybka notatka” w `hiveActionsSection` (bez zmian przycisków, popupu i formatu notatki).
- [x] 2.5 Usunąć zwijaną otoczkę z `Views/WorkFramePanel.elm` i `Views/VarroaPanel.elm` (zwracają treść wewnętrzną z dotychczasowymi `data-testid`); renderować je oraz `BreedingEvaluationForm` jako treść zakładek „Ramka pracy” / „Monitorowanie warrozy” / „Ocena”. Usunąć dopisywanie klucza `"evaluation"` do `expandedHiveSections` w `Update/BreedingEvaluation.elm` i pozostałe odczyty kluczy ula towarowego w `HiveDetail.elm`.
- [x] 2.6 Dodać zakładkę „Poławianie pyłku” jako wyłącznie placeholder tekstowy (PL/EN), bez formularza i zapisu; zweryfikować `make elm_test` (render widoku).

## 3. Pola pomocnicze i listy specjalne

- [x] 3.1 W `jsCutWorkFrameSection` (`frontend/src/js/hives.mjs`, prod + E2E) ustawiać `workFrameCut: true` w dokumencie notatki wycięcia.
- [x] 3.2 W `jsSaveBreedingEvaluation` (`frontend/src/js/notes.mjs`, prod + E2E) ustawiać `breedingEvaluation: true` w dokumencie notatki przeglądu; potwierdzić, że `jsSaveVarroaMeasurement` nadal ustawia `varroaMeasurement: true` w obu trybach.
- [x] 3.3 Dodać port `jsLoadHiveSpecialNotes { apiaryId, hiveId, kind }` → `hiveSpecialNotesReceived { hiveId, kind, notes, error }` w `Ports.elm`, `Main.elm` (subskrypcja + dekoder notatek) i JS: zapytanie `where(poleKind, "==", true)` bez `orderBy`, sortowanie malejąco po kliencie, `trackReads`; tryb E2E filtruje `state.notes[hiveId]` po polu pomocniczym; błąd zwracany w polu `error`.
- [x] 3.4 Dodać stan slotu list specjalnych w `Model` (hiveId + rodzaj + NotLoaded/Loading/Loaded/Failed) oraz ładowanie przy wejściu do zakładki specjalnej wyłącznie, gdy slot nie jest `Loaded` dla tego (ul, rodzaj); odpowiedzi z niepasującym `hiveId`/`kind` ignorować.
- [x] 3.5 Renderować pod panelami funkcji listy z zadania 1.5 (pobrane po polu + legacy z `model.notes`, bez duplikatów), używając `noteItemView` bez kompozytora i paska filtra tagów; dodać stany ładowania, błędu z ponowieniem (ponowny port) i pusty (PL/EN).
- [x] 3.6 Unieważniać slot list specjalnych bieżącego ula przy edycji lub usunięciu jego notatki (`Update/Notes.elm`), tak by lista nie pokazywała starej treści ani usuniętej notatki; zweryfikować testami Elm scenariusze: nowy zapis widoczny bez opuszczania karty, błąd+ponowienie, stan pusty.

## 4. Tłumaczenia (PL/EN)

- [x] 4.1 Dodać etykiety zakładek i placeholder poławiacza w `frontend/src/I18n/HiveDetail.elm` (PL/EN) oraz `"Szybka notatka" -> "Quick note"` w `frontend/src/I18n/HiveActions.elm`; zaktualizować `frontend/tests/LanguageTest.elm`.
- [x] 4.2 Zweryfikować `make elm_test` (przełączenie języka w teście widoku zakładek).

## 5. Testy Elm i E2E

- [x] 5.1 Przenieść w `frontend/tests/HiveSectionsTest.elm` część dotyczącą ula towarowego na zakładki (jeden pasek, domyślna aktywna, warunkowe zakładki, brak zapisu przy przełączeniu, reset); część ulika weselnego pozostawić bez zmian.
- [x] 5.2 Zaktualizować selektory/oczekiwania w testach Elm odwołujące się do zwijanych sekcji ula towarowego (`WorkFrameTest.elm`, `VarroaTest.elm`, `BreedingEvaluationTest.elm`): panele/formularze osiągalne przez zakładki, ten sam zapis notatek.
- [x] 5.3 Zaktualizować E2E (`e2e/views/commercial/hive-detail.spec.js`, `work-frame.spec.js`, `varroa.spec.js`, `commercial-hive-breeding-evaluation.spec.js`): zastąpić rozwijanie sekcji przełączaniem zakładek, zachować dotychczasowe asercje funkcjonalne (zapisy, walidacje, eksport CSV).
- [x] 5.4 Dodać scenariusze E2E: kolejność i warunkowa widoczność zakładek (ramka/warroza/ocena/poławiacz on/off, fallback po wyłączeniu aktywnej), ticki funkcji na górze Ustawień, pola matki tylko w zakładce „Matka”, placeholder poławiacza, odfiltrowane listy (w tym legacy bez pola pomocniczego), stan pusty listy; dopisać wiersze do `e2e/README.md`.
- [x] 5.5 Uruchomić `make elm_test` i `make e2e_test` (poprawić regresje, w tym `expandedHiveSections` ulika).

## 6. Walidacja i domknięcie

- [x] 6.1 Uruchomić `make test_openspec` oraz pełne `make all_test` przed PR.
- [x] 6.2 Po implementacji przejrzeć `README.md` (sekcje Ramka pracy/Warroza/Ocena/„Akcje”) i zaktualizować opisy zwijanych sekcji Karty ula na zakładki, jeśli opisuje je jako zwijane; dodać wpis do `CHANGELOG.md`.
- [x] 6.3 Przy archiwizacji (`openspec archive`) zsynchronizować delty do specyfikacji głównych i poprawić akapity Purpose capability opisujących zwijane sekcje ula towarowego (`akcje-ule-towarowe`, `commercial-hive-work-frame`, `commercial-hive-breeding-evaluation`, `ui-ux-hive-detail`, `collapsible-hive-settings`).
