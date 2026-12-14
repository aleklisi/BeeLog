# Proposal: Zakładki Karty ula towarowego

## Why

Karta ula towarowego (`HiveDetailView`) jest dziś długą listą sekcji — zwijanych (Ustawienia, Przegląd do oceny, Ramka pracy, Monitorowanie warrozy) i zwykłych (korpusy, Akcje, Notatki) — przez którą trzeba przewijać, żeby znaleźć konkretną funkcję. Hodowla matek pokazuje czytelniejszy wzorzec: przełącznik podwidoków („Lista serii”, „Kalendarz prac”, „Zestawienia”, „Dostępność matek”, „Eksport”) renderujący jedną sekcję naraz. Ta zmiana przenosi ten wzorzec na Kartę ula towarowego.

## What Changes

- **BREAKING (UI):** zwijane sekcje Karty ula towarowego zastępuje pasek zakładek wzorowany na podwidokach hodowli matek (`Views/QueenRearing.elm`, `data-testid="qr-view-switcher"`). Ulik weselny (`UlikDetailView`) zachowuje obecne zwijane sekcje bez zmian.
- Zakładki — zawsze obecne, w tej kolejności:
  1. **„Stan ula i notatki”** (domyślna po otwarciu karty): edytor korpusów / konfiguracja gniazda i nadstawek (jak dziś, per typ ula), sekcja „Akcje” ze zmienioną nazwą na **„Szybka notatka”** (te same przyciski akcji i formaty notatek) oraz „Notatki” z istniejącym formularzem, filtrem tagów i „Pokaż więcej”.
  2. **„Matka”**: wyłącznie dane matki pszczelej (opalitek: obecność, kolor, numer) przeniesione z sekcji Ustawień; w Ustawieniach ich już nie ma.
  3. **„Ustawienia”**: pozostałe pola konfiguracyjne (nazwa, typ, parametry ramek/nadstawek, link NFC, poławiacz pyłku jako pole wyboru typu). Na górze Ustawień — przed „Dane Techniczne” — znajdują się przełączniki funkcji (checkboxy): „Używa ramki pracy”, „Monitorowanie warrozy” (gdy globalnie włączone) i „Ul w ocenie” (gdy globalnie włączona ocena).
- Zakładki warunkowe — widoczne tylko, gdy funkcja jest włączona dla tego ula (istniejące flagi, bez nowej konfiguracji):
  - **„Ramka pracy”** — gdy `hive.usesWorkFrame`: istniejący panel wycięcia sekcji (podpowiedź 1–2–3, data, przycisk) oraz odfiltrowana lista notatek o wycięciach ramki pracy.
  - **„Monitorowanie warrozy”** — gdy globalne monitorowanie jest włączone **i** `hive.varroaMonitoringEnabled`: istniejący panel pomiaru i sekcja „Skuteczność leczenia” oraz odfiltrowana lista notatek z pomiarami warrozy.
  - **„Ocena”** — gdy globalna ocena jest włączona **i** `hive.breedingEvaluationEnabled`: istniejący formularz „Przegląd do oceny” (23 pytania, eksport CSV bez zmian) oraz odfiltrowana lista notatek z przeglądami oceny.
  - **„Poławianie pyłku”** — gdy `hive.pollenTrap /= "brak"`: na razie wyłącznie placeholder informacyjny (funkcjonalność poławiania zostanie dodana osobną zmianą); pole wyboru typu poławiacza zostaje w Ustawieniach.
- Odfiltrowane listy w zakładkach Ramka pracy / Monitorowanie warrozy / Ocena pokazują notatki danego typu pobrane zapytaniem po polu pomocniczym w dokumencie notatki: istniejącym `varroaMeasurement == true` (warroza) oraz nowych `workFrameCut == true` (ramka pracy) i `breedingEvaluation == true` (ocena), ustawianych przy zapisie przez istniejące porty zapisu. Starsze notatki bez pola pomocniczego są rozpoznawane po dotychczasowych markerach/tagach spośród załadowanych notatek (fallback, bez migracji danych). Notatki tych typów **pozostają też w głównej liście** „Notatki” zakładki domyślnej; w swoich zakładkach mają dodatkowo edycję/usuwanie/tagi jak zwykłe karty notatek.
- Stan aktywnej zakładki jest sesyjny (tylko w `Model`, bez Firestore i `localStorage`) i resetuje się do „Stan ula i notatki” przy otwarciu karty innego ula — jak obecne `expandedHiveSections`. Wyłączenie funkcji, której zakładka jest aktywna, cofa widok do zakładki domyślnej (analogia: fallback podwidoku warrozy pasieki towarowej).
- Bez zmian: modele danych uli (poza polami pomocniczymi notatek), formaty i markery notatek, wykres warrozy na pasieczysku, eksport CSV ocen, reguły Firestore i kolekcje (zapytania to równość na jednym polu, bez indeksów złożonych).

## Capabilities

### New Capabilities
- `commercial-hive-detail-tabs`: pasek zakładek Karty ula towarowego — kolejność i warunkowa dostępność zakładek, zawartość zakładek domyślnej/Matka/Ustawienia (w tym przełączniki funkcji na górze Ustawień), placeholder „Poławianie pyłku”, sesyjny stan zakładki z resetem i fallbackiem, odfiltrowane listy notatek per typ z polami pomocniczymi i fallbackiem legacy oraz dostępność/i18n/mobilność.

### Modified Capabilities
- `collapsible-hive-settings`: zwijane sekcje pozostają wyłącznie w widoku ulika weselnego; wymagania o zwijanych sekcjach ula towarowego (jeden nagłówek „Ustawienia”, osobny „Przegląd do oceny”, wspólny stan `expandedHiveSections`) przestają dotyczyć Karty ula towarowego.
- `akcje-ule-towarowe`: sekcja **„Akcje”** zmienia nagłówek na **„Szybka notatka”** i mieszka w zakładce „Stan ula i notatki”; pięć przycisków, popup liczby ramek i format notatki bez zmian.
- `commercial-hive-work-frame`: panel wycięcia nie jest już zwijaną sekcją, tylko treścią zakładki „Ramka pracy”; wycięcie zapisuje dodatkowo pole pomocnicze `workFrameCut == true`; checkbox „Używa ramki pracy” zostaje w Ustawieniach (na górze).
- `commercial-hive-breeding-evaluation`: znika wymaganie zwijanej sekcji „Przegląd do oceny” — formularz trafia do zakładki „Ocena”; zapis przeglądu ustawia dodatkowo pole pomocnicze `breedingEvaluation == true`; katalog pytań, format notatki i eksporty bez zmian.
- `varroa-monitoring`: panel pomiaru i „Skuteczność leczenia” nie są już zwijaną sekcją, tylko treścią zakładki „Monitorowanie warrozy” karty ula; checkbox per ul zostaje w Ustawieniach (na górze); pomiary nadal jako notatki `[BeeLog warroza v1]` z `varroaMeasurement == true`.
- `ui-ux-hive-detail`: układ sekcji „Notatki” (kompozytor, pasek filtra tagów, karty, „Pokaż więcej”) obowiązuje w zakładce domyślnej; zakładki specjalne ponownie używają kart notatek dla swoich odfiltrowanych list bez paska filtra tagów.

## Impact

- Kod: `frontend/src/Views/HiveDetail.elm` (pasek zakładek + dispatch treści; wydzielenie treści per zakładka do `Views/WorkFramePanel.elm`, `Views/VarroaPanel.elm`, `Views/BreedingEvaluationForm.elm`, `Views/HiveNotes.elm` bez zmian ich logiki), `Types/Core.elm` (typ zakładki + pole w `Model` + `Msg`), `Main.elm`/`Navigation.elm` (reset przy wejściu do karty), `Update/*` (przełączanie zakładki, fallback przy wyłączeniu funkcji), `I18n/HiveDetail.elm` i `I18n/HiveActions.elm` (etykiety zakładek PL/EN, „Szybka notatka”), `js/notes.mjs` i `js/hives.mjs` (pola pomocnicze przy zapisie wycięcia/oceny + zapytanie list specjalnych w prod i E2E), `Ports.elm` (nowy port ładowania list specjalnych).
- Testy: `make elm_test` (dostępność zakładek, fallback, filtry list, reset stanu), `make e2e_test` (przełączanie zakładek i warunkowa widoczność, odfiltrowane listy, placeholder poławiacza; aktualizacja selektorów zwijanych sekcji ula towarowego), `make test_openspec`.
- Dane: wyłącznie dodatkowe pola pomocnicze na nowo zapisywanych notatkach (`workFrameCut`, `breedingEvaluation`); brak migracji, nowych kolekcji, reguł ani indeksów złożonych. Koszt: jedno zapytanie po jednym polu przy pierwszym wejściu do zakładki specjalnej (jak istniejące zapytanie pomiarów wykresu warrozy).
- BREAKING wyłącznie w warstwie UI/testowej: znikają nagłówki zwijanych sekcji ula towarowego (`hive-section-settings`, `hive-section-evaluation`, `hive-section-work-frame`, `hive-section-varroa`) i ich `aria-expanded`; testy E2E/Elm używające tych selektorów wymagają aktualizacji. Dane i API portów zapisu notatek pozostają zgodne (dodanie pól jest wstecznie zgodne).

## Decisions

1. **Notatki specjalne zostają też w głównej liście.** Notatki wycięć ramki pracy, pomiarów warrozy i przeglądów oceny nadal występują w „Notatkach” zakładki „Stan ula i notatki”; zakładki specjalne są dodatkowym odfiltrowanym widokiem tych samych dokumentów (jedno źródło prawdy, bez ukrywania historii). Potwierdzone przez użytkownika 2026-12-14.
2. **Listy specjalne po polach pomocniczych Firestore.** Warroza używa istniejącego `varroaMeasurement == true`; dla ramki pracy i oceny zapis ustawia nowe pola `workFrameCut == true` i `breedingEvaluation == true` (prod i E2E). Starsze notatki bez tych pól są rozpoznawane po markerze `[BeeLog ramka pracy v1]`/tagu „Ramka pracy”, parserze `[BeeLog warroza v1]` i parserze `[BeeLog ocena hodowlana v1]` spośród załadowanych notatek, bez migracji. Lista specjalna usuwa duplikaty po identyfikatorze notatki. Potwierdzone przez użytkownika 2026-12-14 („jeśli to pomoże, dodaj dodatkowe pole pomocnicze w Firestore dla każdego z tych typów notatek”).
3. **Stan zakładki sesyjny z resetem.** Aktywna zakładka żyje tylko w `Model` (bez Firestore/`localStorage`), domyślnie „Stan ula i notatki”, reset przy otwarciu innego ula. Potwierdzone przez użytkownika 2026-12-14.
4. **Ticki funkcji na górę Ustawień.** W zakładce „Ustawienia” pierwsze są checkboxy funkcji w kolejności zakładek: „Używa ramki pracy”, „Monitorowanie warrozy”, „Ul w ocenie” (te dwa ostatnie tylko przy włączonych globalnie modułach). Checkbox „Czy jest nadstawka” zostaje przy parametrach leżaka w „Dane Techniczne”, bo pokazuje zależne od niego pola nadstawki. Potwierdzone przez użytkownika 2026-12-14.
