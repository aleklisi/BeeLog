# Design

## Context
Zobacz `proposal.md` za motywacją i zakresem. BeeLog to PWA w Elm MVU z Firebase Auth i Cloud Firestore. Ule towarowe (`Hive`) są dokumentami `hives/{hiveId}` edytowanymi w `HiveDetailView` przez generyczne `UpdateHiveField` oraz port `jsUpdateHive` (`frontend/src/index.js`); sekcja „Ustawienia” jest tam jedyną zwijaną sekcją konfiguracyjną. Notatki ula (`Note`: `text`, `authorId`, `authorEmail`, timestampy) nie mają dziś pola tagów — zapisuje je port `jsSaveNote`. Alerty To-Do są wyliczane w `frontend/src/Todo/Rules.elm` (`hiveRules`) z modelu `TodoItem` (`Critical`/`Warning`/`Info`); pozycje krytyczne mają czerwony badge w `Views/Todo.elm`. Lista notatek w karcie ula jest stronicowana, więc stan potrzebny regule alertu nie może polegać wyłącznie na wczytanych notatkach.

## Goals / Non-Goals

**Goals:**
- Flaga „Używa ramki pracy” per ul towarowy w sekcji „Ustawienia”, domyślnie wyłączona, bez ustawienia globalnego.
- Panel ramki pracy poza zwijanymi Ustawieniami: podpowiedź kolejnej sekcji (cykl 1, 2, 3) i formularz wycięcia z datą.
- Wycięcie = jedna notatka historii z tagiem „Ramka pracy” + aktualizacja pól stanu ula.
- Alert To-Do `Critical` po ponad 7 dniach od ostatniego wycięcia (przed pierwszym: od włączenia), znikający po wycięciu lub wyłączeniu flagi.
- Minimalne pole `tags` w `Note` z chipami na liście notatek.

**Non-Goals:**
- Wsparcie w ulikach weselnych, hodowli matek i publicznych widokach.
- Globalny przełącznik użytkownika, konfigurowalna liczba sekcji lub próg dni, wiele ramek w ulu.
- Ręczne tagowanie zwykłych notatek, edycja tagów, filtrowanie po tagach, powiadomienia push.
- Czerwony „!” na karcie pasieczyska (mechanizm `ApiaryList` dotyczy dziś wyłącznie ulików weselnych) — alert realizowany jest jako pozycja To-Do.

## Decisions

- **Pola ula:** `usesWorkFrame : Bool` (domyślnie `False`), `workFrameEnabledAt : String` (`YYYY-MM-DD`/`""`), `lastWorkFrameSection : Int` (`0`–`3`), `lastWorkFrameCutDate : String` (`YYYY-MM-DD`/`""`) w `Types/Core.elm`; dekodowanie z wartościami domyślnymi w `decodeHives`; obsługa w `jsUpdateHive`/E2E w `index.js` analogicznie do `hasSuper`. Alternatywa (wyliczanie cyklu z notatek) odrzucona: parsowanie tekstu notatek jest kruche przy edycji, a lista notatek jest stronicowana, więc reguła To-Do mogłaby milczeć przy niewczytanych notatkach. Pola stanu są jedynym źródłem cyklu i alertu; notatka jest zapisem historii.
- **Cykl:** czysta funkcja `nextWorkFrameSection : Int -> Int` (`0 -> 1`, inaczej `n % 3 + 1`) w `Types/Helpers.elm` lub `Todo`/nowym module, współdzielona przez panel i opis alertu. Formularz trzyma wybranej sekcji (domyślnie podpowiedź, dozwolone 1–3).
- **Wycięcie:** komunikat `CutWorkFrameSection apiaryId hiveId date section`; walidacja: data niepusta i nieprzysła (`currentDate`), sekcja 1–3. Sukces: `jsSaveNote` z tekstem `[BeeLog ramka pracy v1] Wycięto sekcję N ramki pracy. [SEKCJA] N [DATA] YYYY-MM-DD` i `tags = ["Ramka pracy"]`, oraz `jsUpdateHive` ustawiający `lastWorkFrameSection` i `lastWorkFrameCutDate`. Kolejność: najpierw notatka; pola ula aktualizowane po jej powodzeniu (potwierdzenie z `index.js`), błąd zachowuje szkic formularza. Ewentualne niepowodzenie drugiego zapisu nie cofa notatki — stan odbuduje się kolejnym wycięciem (udokumentowane ryzyko).
- **Tagi notatek:** `tags : List String` w `Note` (domyślnie `[]`), dekoder, pole w porcie `jsSaveNote` i zapisie Firestore, chipy w `noteItemView` tylko gdy lista niepusta. Model jest współdzielony ze zmianą `commercial-hive-note-tagging` (ogólne tagowanie: lista standardowa, tagi własne ≤ 24 znaków, limit 5, filtr) — ta zmiana tylko automatycznie nadaje przy wycięciu tag własny `Ramka pracy` i nie buduje edytora/filtra tagów; jeśli zmiana tagowania wdroży pole wcześniej, zadanie 1.1/1.3/3.4 sprowadza się do weryfikacji współużytkowania. Wstecznie zgodne: stare notatki dekodują się z pustą listą. Tag zapisywany jest dosłownie po polsku (tak jak tekst notatki zawiera numer sekcji), niezależnie od języka interfejsu.
- **Checkbox:** w `HiveDetailView`, w sekcji „Ustawienia”, przez dedykowany komunikat (nie samo generyczne `UpdateHiveField`), bo przejście `false -> true` przy braku wycięć zapisuje dodatkowo `workFrameEnabledAt = currentDate`. Wyłączenie nie czyści pól stanu.
- **Panel:** odrębna sekcja operacyjna w `HiveDetailView` nad „Notatkami” (nie wewnątrz zwijanych Ustawień, zgodnie ze specyfikacją `collapsible-hive-settings`: praca operacyjna pozostaje widoczna), renderowana tylko gdy `hive.usesWorkFrame`. Stan formularza w `Model`: `workFrameCutDate`, `workFrameSelectedSection`.
- **Alert:** gałąź w `hiveRules` (`Todo/Rules.elm`): tylko gdy `hive.usesWorkFrame`; data odniesienia = `lastWorkFrameCutDate` (jeśli niepusta), inaczej `workFrameEnabledAt`; różnica dni przez `Types.Helpers` (`dateToDays`/`parseDate`) względem `currentDate` — uwaga: `hiveRules` dostaje dziś `currentEpoch`, więc do wyliczenia potrzebny jest też `currentDate` (rozszerzenie `TodoInput`/sygnatury), albo konwersja epoch→data. `diffDays > 7` ⇒ `TodoItem` `Critical`, id `todoItemId "hive" hive.id "work-frame-overdue"`, `dueDate = reference + 7 dni`, opis z `nextWorkFrameSection hive.lastWorkFrameSection`, `actionLabel` „Otwórz ul”. Brak dat odniesienia ⇒ brak pozycji (jak reguła inspekcji przy braku notatek).
- **i18n:** wszystkie napisy przez `I18n.elm` (PL/EN) i `t.localize` w widokach; tag `Ramka pracy` pozostaje stałą wartością zapisywaną w danych (EN: stała techniczna, widoczna także w EN — świadomy kompromis jak klucze `[SEKCJA]`; ewentualne tłumaczenie taga do rozważenia w zmianie tagowania).
- **Testy:** unit testy funkcji cyklu i reguły To-Do (`frontend/tests/TodoTest.elm`, nowy `WorkFrameTest.elm` lub w `HiveSectionsTest.elm`), testy dekoderów pól domyślnych, E2E: włączenie flagi, wycięcie sekcji 1 → notatka z tagiem i podpowiedź 2, alert po przesunięciu daty. Wyłącznie przez `make` (`make elm_test`, `make e2e_test`, `make rules_test`, `make test_openspec`).

## Risks / Trade-offs
- **Rozjazd notatki i stanu ula** (awaria między zapisami, ręczne usunięcie notatki) → Mitigation: najpierw notatka, potem pola; usunięcie/edycja notatki celowo nie cofa cyklu (decyzja 2 w proposal).
- **Alert natychmiast po ponownym włączeniu** przy starym ostatnim wycięciu → świadome zachowanie (niezależne przypomnienie działa po wznowieniu); do potwierdzenia z użytkownikiem (Q1 w notes).
- **Pole `tags` i zmiana `commercial-hive-note-tagging`** realizują ten sam model równolegle → Mitigation: jedna definicja pola (typ, dekoder, port), zadania oznaczone jako współużytkowanie; „Ramka pracy” jako tag własny, automatyczne nadanie jest wyjątkiem od „braku tagowania automatycznego” tamtej zmiany i dotyczy wyłącznie notatek wycięć.
- **Daty jako stringi `YYYY-MM-DD`** → Mitigation: istniejące helpery dat w `Types.Helpers`; walidacja pustych/uszkodzonych wartości w regule i formularzu (uszkodzona data ⇒ brak alertu).
- **Offline/PWA:** zapisy idą istniejącymi portami Firestore; brak zmian w kolejkowaniu offline.

## Migration Plan
Bez migracji: nowe pola ula i notatki mają wartości domyślne (`false`/`""`/`0`/`[]`), istniejące dokumenty działają bez zmian. Rollback = wycofanie kodu; zapisane pola i tagi pozostają nieszkodliwe.
