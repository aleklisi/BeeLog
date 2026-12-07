# Notatki i pytania — widok To-Do

## Potwierdzone decyzje
- To-Do jest automatycznie generowane z istniejących danych; brak ręcznego CRUD w wersji 1.
- Pozycje znikają po rozwiązaniu problemu; nie ma zamkniętych/odroczonych zadań.
- Źródła: ule towarowe, uliki weselne i serie hodowlane; ustawienia są pomijane.
- `TodoItem` ma stabilny `id`, wagę (`krytyczny`/`ostrzeżenie`/`informacja`), tytuł, opis, cel, termin i etykietę akcji.
- Kolejność: waga → termin rosnąco (bez terminu na końcu) → tytuł alfabetycznie; limit 200; grupowanie po wadze.
- Badge w menu liczy tylko krytyczne i ostrzeżenia; „99+” powyżej 99; ukryty przy zerze.
- To-Do w menu jest zawsze widoczne dla zalogowanego użytkownika, także bez modułów opcjonalnych.
- Nawigacja: `HiveDetailView`, `UlikDetailView`, `QueenRearingBatchView`; powrót przez zapamiętany `TodoView`.
- Reguły ulików korzystają z `ulikAttentionReasons`, a serii z `Domain.nextAction`; bez zmiany progów.

## Rozstrzygnięte pytania

- **Znacznik inspekcji:** wersja 1 opiera się wyłącznie na najnowszym znaczniku notatki; nie dodajemy `lastInspectionAt`. Gdy notatek nie ma albo znacznika nie da się tanio pobrać, pomijamy tylko tę regułę.
- **Pozycje informacyjne:** są widoczne od razu; filtr lub zwijanie to ewentualna późniejsza iteracja.
- **Limit:** stały limit 200 pozycji, a nie ustawienie użytkownika.
- **Identyfikator serii:** przekazujemy dokładnie tę wartość stringową, której używa istniejąca trasa do `QueenRearingBatchView`; potwierdzamy ją w kodzie przed podłączeniem nawigacji.

## Notatki implementacyjne
- Nowy moduł domenowy (np. `Types.Todo` lub `Todo/Rules.elm`) powinien zawierać czyste funkcje `todoItems : ... -> List TodoItem`, aby testować reguły bez HTML.
- `id` buduj z rodzaju źródła i identyfikatorów, np. `hive:{apiaryId}:{hiveId}:no-queen`; nie używaj tytułu ani indeksu listy.
- Do łączenia użyj `Dict.fromList (List.map (\x -> ( x.id, x )) ...)` dla reproduktorek, pasieczysk, uli i ulików; unikaj `List.filter` wewnątrz `List.map` po pełnych kolekcjach.
- Najnowszy znacznik notatki ula (`lastNoteAt`) wymaga albo lekkiego zapytania zbiorczego, albo rozszerzenia modelu; do czasu wdrożenia regułę można pominąć, ale nie może to blokować pozostałych pozycji.
- Daty ulików i serii porównuj przez istniejące helpery (`parseDate`, `validDateDays`, `Domain.addCalendarDays`), nie przez `Date`/UTC.
- Dla serii unikaj dwóch pozycji o tym samym problemie: najpierw sprawdź `nextAction`/`deadlineEpoch`, a dopiero potem dodawaj fallback.
- Znacznik powrotu najlepiej trzymać jako `todoReturnView : Maybe ViewState`; ustawiaj go tylko przy nawigacji z To-Do i czyść po powrocie oraz przy każdej innej nawigacji.
- Badge licz z tej samej listy po deduplikacji i przed limitem 200, aby licznik odpowiadał rzeczywistej liczbie pilnych zadań.
- Testy E2E mogą wymagać stabilnych `data-testid` dla pozycji, np. `todo-item-{id}` i `todo-severity-{severity}`.
- Należy zaktualizować oczekiwania specyfikacji `main-navigation` o nową pozycję To-Do i badge; w tej zmianie nie edytujemy jednak plików poza katalogiem zmiany.
