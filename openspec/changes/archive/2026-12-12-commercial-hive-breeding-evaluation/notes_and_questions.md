# Notatki i pytania — ocena hodowlana uli towarowych

## Decyzje (potwierdzone)

1. **Model przeglądu:** wiele przeglądów w czasie, każdy z datą; historia jest widoczna jako kolejne notatki ula. Odrzucono pojedynczy, nadpisywany formularz i osobną podkolekcję ocen.
2. **Zapis:** szkic w pamięci + jawny przycisk „Zapisz przegląd”; brak autosave. Po sukcesie formularz się czyści, a sekcja pozostaje otwarta.
3. **Trwałość:** zapis tworzy wyłącznie normalną notatkę w `hives/{hiveId}/notes`. Nie powstaje dokument oceny ani nowa kolekcja. Konsekwencją jest brak wczytywania poprzedniego przeglądu do formularza; notatkę można edytować lub usunąć istniejącymi akcjami.
4. **Zakres pytań:** 23 pytania w 5 sekcjach + data przeglądu, ocena ogólna 1–5, rekomendacja i dodatkowe uwagi. Nie dodajemy innych pytań merytorycznych.
5. **Kompletność:** data jest wymagana, pozostałe odpowiedzi opcjonalne; notatka zawsze zawiera wszystkie 23 pytania, a brak odpowiedzi to „—”.
6. **Domyślne wartości:** globalna flaga `enableBreedingEvaluation` i flaga ula `breedingEvaluationEnabled` są domyślnie `false`, także dla istniejących użytkowników bez zapisanego pola.
7. **Globalny przełącznik:** w Ustawieniach → Pasieczyska towarowe, bezpośrednio pod „Włącz Pasieczyska Towarowe”; nieaktywny przy wyłączonym module towarowym, z zachowaniem zapisanej wartości.
8. **Flaga ula:** checkbox „Ul w ocenie” w sekcji „Ustawienia” tylko przy włączonej ocenie globalnej; zapis natychmiastowy.
9. **Sekcja oceny:** drugi zwijany komponent „Przegląd do oceny” pod sekcją „Ustawienia”, poza jej treścią; widoczny także przy zwiniętych ustawieniach; domyślnie zwinięty; stan tylko sesyjny.
10. **Format notatki:** znacznik `[BeeLog ocena hodowlana v1]` + stabilne klucze `[DATA]`, `[OCENA]`, `[REKOMENDACJA]`, `[Q1]`–`[Q23]`, podklucze Q9/Q16/Q17/Q19/Q20/Q21 i końcowe `[UWAGI]`. Etykiety są tłumaczone, klucze stałe. To kontrakt eksportu.
11. **Eksport bieżącego ula:** przycisk w sekcji oceny, okno „Od”/„Do”, tylko bieżący ul, filtr po dacie przeglądu z fallbackiem na datę zapisu, CSV szeroki.
12. **Eksport z Ustawień:** przycisk pod globalnym przełącznikiem, wszystkie ule towarowe użytkownika ze wszystkich pasieczysk, ale wyłącznie te z aktualnie zaznaczonym „Ul w ocenie”. Ule z wyłączoną flagą są pomijane. Zakres potwierdzony przez użytkownika; wariant „wszystkie ule bez względu na flagę” został odrzucony.
13. **Zakres dat:** włączny; „Od” domyślnie 1 stycznia bieżącego roku, „Do” dzisiaj; „Do” nie może być wcześniejsze niż „Od”.
14. **CSV:** jedna notatka = jeden wiersz; kolumny z datami, identyfikatorami i nazwami pasieczyska/ula, autorem, pytaniami, oceną, rekomendacją i uwagami; UTF-8 BOM, `;`, CRLF, escapowanie jak w istniejącym eksporcie.
15. **Brak nowych reguł i kolekcji:** istniejące reguły Firestore i istniejące dokumenty wystarczają. Brak publicznego dostępu, Cloud Functions i nowych indeksów.
16. **Cykl życia:** wyłączenie flag ukrywa UI, ale nie usuwa danych; ponowne włączenie przywraca widoczność.
17. **Poza zakresem:** ocena ulików weselnych, automatyczny scoring, rankingi, wykresy, eksport z listy uli/pasieczyska, zmiany w profilach publicznych.

## Rozstrzygnięte pytania (Grill me)

1. **Czy przegląd ma być pojedynczy, czy wielokrotny?** Decyzja: wiele przeglądów z datą. Historia to notatki; nie tworzymy strukturalnej kolekcji ocen.
2. **Jak zapisywać i edytować?** Decyzja: szkic + jawny zapis. Zapisane przeglądy są normalnymi notatkami, więc edycja i usuwanie odbywają się przez istniejące akcje notatek; formularz nie wczytuje historii.
3. **Czy zapis tworzy dokument oceny i notatkę?** Decyzja: tylko notatka. Odrzucono dokument + notatkę oraz opcjonalną notatkę, ponieważ użytkownik chce jednego, prostego mechanizmu.
4. **Jaki zestaw pytań?** Decyzja: 23 pytania + metadane (data, ocena ogólna, rekomendacja, uwagi). Odrzucono skrócony zestaw i dodatkowe pytania merytoryczne.
5. **Czy wymagać kompletu odpowiedzi?** Decyzja: wymagana jest tylko data; notatka zawiera wszystkie pytania z „—” dla braków.
6. **Jak zapewnić wiarygodny eksport z notatek?** Decyzja: stały format tekstu ze stabilnymi kluczami; bez ukrytych pól i bez blokady edycji. Parser jest tolerancyjny, a ręczna edycja może zmienić wynik eksportu.
7. **Jaki zakres ma eksport z poziomu ula?** Decyzja: tylko bieżący ul.
8. **Jaki zakres ma eksport z Ustawień?** Decyzja: wszystkie ule towarowe użytkownika, ale wyłącznie te aktualnie oznaczone „Ul w ocenie”, ze wszystkich pasieczysk.
9. **Po jakiej dacie filtrować?** Decyzja: po dacie przeglądu `[DATA]`; fallback na datę zapisu notatki, gdy data jest nieczytelna.
10. **Gdzie umieścić eksport z Ustawień?** Decyzja: w sekcji Pasieczyska towarowe, bezpośrednio pod przełącznikiem oceny; przycisk nieaktywny przy wyłączonej ocenie globalnej.

## Fakty ustalone z kodu (AI-resolvable)

- Ustawienia użytkownika są dekodowane w `frontend/src/Types/Decoders.elm` funkcją `decodeUserSettings`; brakujące pola mają wartości domyślne przez `optionalSetting`. Nowa flaga musi tam otrzymać `False`.
- Ustawienia są zapisywane portem `jsSaveUserSettings` w `frontend/src/Main.elm` i obsługiwane w `frontend/src/index.js` (w tym stan `window.__E2E__`).
- Model użytkownika i ustawień znajduje się w `frontend/src/Types/Core.elm` (`UserSettings`, `Model`, komunikaty).
- Pola ula są dekodowane w `frontend/src/Types/Decoders.elm` (`decodeHives`), mapowane z Firestore w `frontend/src/index.js` (`mapHiveDoc`) i aktualizowane przez `UpdateHiveField` / `jsUpdateHive` lub `jsUpdateHiveFull`.
- Sekcja „Ustawienia” ula jest renderowana w `frontend/src/Views/HiveDetail.elm` przez `Ui.collapsibleSection`; stan rozwinięcia jest w `model.expandedHiveSections` i przełączany przez `ToggleHiveSection` w `frontend/src/Main.elm`.
- Sekcja Pasieczyska towarowe w Ustawieniach jest w `frontend/src/Views/Settings.elm`; istniejący przełącznik to `commercial-apiaries-toggle`.
- Notatki są zapisywane przez `jsSaveNote` do `hives/{hiveId}/notes`, a lista notatek jest obsługiwana przez `jsLoadNotes` i `notesReceived` (`frontend/src/index.js`, `frontend/src/Main.elm`, `frontend/src/Views/HiveDetail.elm`).
- Notatki są renderowane jako zwykły tekst z `white-space: pre-wrap`; nie mają pola typu ani metadanych specyficznych dla oceny.
- Istniejący eksport CSV używa `jsDownloadCsv` i konwencji z `frontend/src/QueenRearing/Csv.elm`: BOM `\uFEFF`, separator `;`, CRLF, escapowanie pól.
- Reguły Firestore dla `hives` i podkolekcji są w `firestore.rules`; odczyt/zapis notatek i pól ula wymaga własności pasieczyska. Nie ma potrzeby nowych reguł dla nowych pól w istniejących dokumentach.
- W projekcie nie ma jeszcze zaimplementowanego udostępniania pasieczysk (`apiary-sharing-between-users` jest zmianą, nie kodem); eksport może korzystać z istniejących, autoryzowanych zapytań właściciela.

## Otwarte pytania

Brak pytań blokujących. Poniższe kwestie są świadomie odłożone i nie blokują implementacji:

1. **Czy dodać podgląd historii przeglądów wewnątrz sekcji oceny?** Nie w tej zmianie; historia jest w notatkach. Właściciel: produkt. Wpływ: brak, ponieważ notatki są kompletne. Nie blokuje.
2. **Czy dodać paginację/indeks dla bardzo dużych eksportów?** Nie w tej zmianie; eksport jest jawny i ograniczony do danych użytkownika. Właściciel: produkt/technika. Wpływ: koszt odczytów przy bardzo dużej liczbie notatek. Nie blokuje.
3. **Czy ocena ma być dostępna dla współpracowników po wdrożeniu udostępniania pasieczysk?** Zachowanie będzie zgodne z przyszłymi regułami dostępu; obecna specyfikacja nie dodaje nowych reguł. Właściciel: produkt. Wpływ: przyszła zmiana reguł. Nie blokuje.
4. **Czy dodać dodatkowe pytania merytoryczne (przezimowanie, rabunek, zachowanie przy miodobraniu)?** Świadomie poza zakresem; użytkownik wybrał zestaw 23 pytań + metadane. Właściciel: produkt. Wpływ: rozszerzenie formularza i notatki. Nie blokuje.

## Pominięte obszary checklisty i uzasadnienie

- **Offline/PWA:** funkcja nie dodaje nowych zapisów offline ani własnego cache; korzysta z istniejącego przepływu notatek i ustawień. Brak dodatkowych wymagań.
- **Wydajność i koszt odczytów:** eksport jest inicjowany przez użytkownika i ograniczony do jego danych; nie dodajemy listenerów ani zapytań w tle. Koszt globalnego eksportu jest świadomym kompromisem opisanym w `design.md`.
- **Uprawnienia i bezpieczeństwo:** brak nowych kolekcji i pól publicznych; obowiązują istniejące reguły. Testy reguł potwierdzają brak rozszerzenia dostępu.
- **Przypadki brzegowe:** ujęto datę przyszłą, nieprawidłowy zakres, brak danych, notatkę bez znacznika, brakujące klucze, fallback daty, edycję notatki, wyłączenie flag i puste odpowiedzi.
- **Tryb ciemny i mobile:** ujęte w wymaganiu dostępności i testach E2E.
- **Testy i kryteria akceptacji:** ujęte w `tasks.md` i scenariuszach `spec.md`.

## Uwagi implementacyjne

- **Dekodery:** nowe pola muszą mieć bezpieczne wartości domyślne, aby stare dokumenty i ustawienia działały bez migracji.
- **Zapis flagi ula:** użyć istniejącej ścieżki aktualizacji ula; jeśli `jsUpdateHive` przyjmuje stringi, rozważyć `jsUpdateHiveFull` z booleanem albo rozszerzyć parsowanie o `breedingEvaluationEnabled`, aby uniknąć zapisania `"true"` jako string.
- **Stan formularza:** trzymać w `Model` jako rekord z polami tekstowymi/liczbowymi; nie zapisywać w `localStorage`. Przy zmianie ula resetować szkic, aby odpowiedzi nie przeciekały między ulami.
- **Q17:** modelować jako listę wierszy `{ flow : String, kg : String }`; suma liczona przy formatowaniu, z obsługą pustych wierszy i separatorów dziesiętnych.
- **Q20:** „Brak” jako opcja wykluczająca; przy zaznaczeniu choroby odznaczać „Brak”. Pole „Inne” pokazywać tylko po wybraniu „Inne”.
- **Parser:** akceptować notatki z markerem; klucze rozpoznawać na początku linii; wartość brać po pierwszym `": "` za kluczem, a jeśli go nie ma — po `]`. `[UWAGI]` czytać do końca notatki. Nie polegać na etykietach.
- **Eksport bieżącego ula:** pobrać wszystkie notatki ula, nie tylko aktualnie załadowaną stronę; w E2E uwzględnić notatki spoza pierwszej strony.
- **Eksport globalny:** pobrać pasieczyska towarowe użytkownika, następnie ule z `breedingEvaluationEnabled == true`, następnie notatki każdego ula. Pominąć uliki weselne. Rozważyć ograniczenie równoległości zapytań, aby nie przeciążyć Firestore.
- **CSV:** użyć istniejącego wzorca `QueenRearing.Csv.escapeField` lub wspólnego helpera; nie duplikować logiki escapowania. Nagłówki tłumaczyć, ale kolejność kolumn stała.
- **Modal:** użyć istniejącego stylu modali/akcji; zapewnić `role="dialog"`, `aria-modal`, tytuł, Escape i powrót fokusu.
- **Test IDs:** `breeding-evaluation-toggle`, `breeding-evaluation-export`, `hive-breeding-evaluation-toggle`, `hive-evaluation-section`, `hive-evaluation-export`, `evaluation-export-dialog`, `evaluation-export-from`, `evaluation-export-to`, `evaluation-export-confirm`.
- **E2E:** rozszerzyć `window.__E2E__` o flagi ustawień i uli oraz notatki z przeglądami; testować eksport przez pobranie pliku lub przechwycenie portu `jsDownloadCsv`.
- **Testy reguł:** dodać przypadek, że osoba postronna nie może ustawić `breedingEvaluationEnabled` ani czytać notatek z oceną; nie zmieniać reguł, jeśli macierz już to pokrywa.
- **Brak migracji:** stare ustawienia i ule bez pól dekodują się jako `false`; nie ma potrzeby skryptu migracyjnego.

## Definition of done (Grill me)

- Każde wymaganie ma co najmniej jeden scenariusz WHEN/THEN/AND — tak.
- Brak sprzeczności z istniejącymi specyfikacjami; zmodyfikowano `collapsible-hive-settings`, aby jawnie dopuścić drugą sekcję — tak.
- Wszystkie pytania rozstrzygnięte lub jawnie odłożone z właścicielem i wpływem — tak.
- Każdy pominięty obszar checklisty ma uzasadnienie — tak.
- `make test_openspec` przechodzi w trybie strict — do potwierdzenia po zapisie plików.
- `#TO_REVIEW` zdjęty dopiero po spełnieniu powyższych — specyfikacja nie zawiera `#TO_REVIEW`.
