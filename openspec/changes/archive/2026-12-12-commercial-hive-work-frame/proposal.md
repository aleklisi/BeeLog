# Proposal: Ramka pracy w uliach towarowych

## Why
Pszczelarz prowadzący ule towarowe z ramką pracy musi pamiętać, kiedy ostatnio wyciął sekcję ramki i którą sekcję ma wyciąć następną. Obecnie BeeLog nie wspiera tego cyklu: nie ma flagi ula, podpowiedzi kolejnej sekcji ani przypomnienia, gdy od ostatniego wycięcia mija ponad tydzień. Taka luka łatwo kończy się pominiętą sekcją i zaniedbaną ramką pracy.

## What Changes
- Nowa flaga per ul towarowy `usesWorkFrame` (domyślnie `false`) z checkboxem **„Używa ramki pracy”** w zwijanej sekcji **„Ustawienia”** karty ula towarowego (`HiveDetailView`). Funkcja dotyczy wyłącznie uli towarowych — nie pojawia się w ulikach weselnych ani w hodowli matek i nie ma globalnego przełącznika w Ustawieniach użytkownika.
- Gdy flaga jest zaznaczona, w karcie ula (poza zwijanymi Ustawieniami, jako akcja operacyjna) pojawia się panel **„Ramka pracy”** z podpowiedzią kolejnej sekcji do wycięcia oraz formularzem wycięcia: data wycięcia (domyślnie dzisiaj) i przycisk **„Wytnij sekcję N”**.
- Cykl sekcji jest stały: pierwsza sekcja to **1**, po wycięciu 1 następna to **2**, po 2 — **3**, po 3 ponownie **1** (1, 2, 3, 1, 2, 3, …). Podpowiedź wynika z ostatnio wyciętej sekcji; pszczelarz może ręcznie wybrać inną sekcję (1–3), a cykl kontynuowany jest od faktycznie wyciętej.
- Każde wycięcie dodaje do historii ula zwykłą notatkę ze stabilnym tekstem (m.in. numer wyciętej sekcji i data wycięcia) oraz tagiem **`Ramka pracy`** widocznym na liście notatek.
- Gdy od ostatniego wycięcia sekcji (albo od włączenia ramki pracy, jeśli jeszcze nic nie wycięto) minęło **ponad 7 dni**, aplikacja generuje alert w widoku To-Do: pozycję o wadze **krytyczny** (czerwony badge), kierującą do karty ula. Pozycja znika po wycięciu sekcji lub po odznaczeniu flagi.
- Zachowanie spójności z architekturą BeeLog: Elm MVU, Cloud Firestore, i18n PL/EN, tryb jasny/ciemny, dostępność oraz testy przez `make` (`make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`).

## Decisions
1. **Tylko ule towarowe, tylko per ul:** flaga `usesWorkFrame` jest polem dokumentu ula towarowego (`hives/{hiveId}`), domyślnie `false`; brak pola w starszych dokumentach oznacza `false`. Nie dodajemy globalnego przełącznika użytkownika (inaczej niż w monitorowaniu warrozy) ani wsparcia w ulikach weselnych; jedyne miejsce edycji to sekcja „Ustawienia” karty ula towarowego.
2. **Stan operacyjny na ulu, historia w notatkach:** oprócz flagi ul przechowuje `lastWorkFrameSection` (`0` = jeszcze nic nie wycięto, inaczej `1`–`3`), `lastWorkFrameCutDate` (`YYYY-MM-DD` lub puste) oraz `workFrameEnabledAt` (`YYYY-MM-DD` lub puste). Pola aktualizowane są przy wycięciu razem z utworzeniem notatki, dzięki czemu reguła To-Do nie zależy od tego, czy notatki ula są akurat wczytane (lista notatek jest stronicowana). Notatka pozostaje czytelną historią dla użytkownika; usunięcie/edycja notatki nie cofa cyklu sekcji ani daty ostatniego wycięcia.
3. **Cykl 1→2→3→1:** kolejna sekcja to `1`, gdy nic nie wycięto, w przeciwnym razie `ostatnia % 3 + 1`. Panel podpowiada tę sekcję, ale pozwala wybrać ręcznie 1, 2 lub 3; zapisywana jest sekcja faktycznie wybrana do wycięcia.
4. **Wycięcie jako jedna akcja:** formularz wymaga daty wycięcia (domyślnie dzisiaj, nie z przyszłości, niepusta). Jedno kliknięcie przycisku tworzy jedną notatkę i aktualizuje pola stanu ula na wyciętą sekcję i datę z formularza. Błąd zapisu nie aktualizuje stanu i zachowuje wpisane dane.
5. **Notatka z tagiem „Ramka pracy”:** wycięcie tworzy zwykłą notatkę w `hives/{hiveId}/notes`, ze stałym tekstem zawierającym `[SEKCJA]` i `[DATA]` oraz polem `tags = ["Ramka pracy"]`. Model tagów (`tags : List String`, domyślnie pusta lista, chipy na liście notatek) współdzieli z równoległą zmianą `commercial-hive-note-tagging`, która definiuje ogólne tagowanie notatek (limit 5, tagi własne, filtr); ta zmiana jedynie nadaje tag „Ramka pracy” automatycznie przy wycięciu i nie implementuje edytora tagów ani filtra. „Ramka pracy” nie należy do listy standardowej tamtej zmiany, więc zapisywana jest jako tag własny (12 znaków, mieści się w limicie 24). Która zmiana wdroży pole `tags` pierwsza, druga je tylko współużytkuje.
6. **Alert po ponad 7 dniach:** reguła w `Todo.Rules.hiveRules` tworzy pozycję `Critical` (czerwony badge w To-Do) o stabilnym id `hive:{hiveId}:work-frame-overdue`, gdy `usesWorkFrame` jest włączone, istnieje data odniesienia (ostatnie wycięcie, a przed pierwszym wycięciem — data włączenia) i różnica dni jest **większa niż 7** (w 7. dniu alertu jeszcze nie ma). Termin pozycji to data odniesienia + 7 dni; opis wskazuje kolejną sekcję do wycięcia; akcja `TodoHive` otwiera kartę ula.
7. **Pierwsze wycięcie liczone od włączenia:** przy przejściu flagi z `false` na `true`, gdy nie ma jeszcze żadnego wycięcia, `workFrameEnabledAt` ustawiane jest na dzisiaj, więc alert nie pojawia się od razu po włączeniu. Gdy wycięcie już istnieje, od ponownego włączenia liczy się ostatnie wycięcie (alert może pojawić się natychmiast, jeśli minęło ponad 7 dni).
8. **Wyłączenie nie kasuje danych:** odznaczenie flagi ukrywa panel, usuwa alert z To-Do i zachowuje pola stanu oraz wszystkie notatki z tagiem. Ponowne zaznaczenie przywraca panel i cykl w miejscu, w którym je przerwano.
9. **Brak nowych kolekcji i reguł:** dane pozostają w istniejących dokumentach `hives/{hiveId}` i `hives/{hiveId}/notes`; wystarczają istniejące reguły Firestore. Bez Cloud Functions, publicznych widoków i nowych indeksów. Brak migracji — nowe pola mają wartości domyślne.
10. **Poza zakresem:** konfiguracja liczby sekcji i progu dni (stałe: 3 sekcje, 7 dni), wiele ramek pracy w jednym ulu, powiadomienia push, globalny przełącznik, wsparcie ulików weselnych, edycja tagów zwykłych notatek, automatyczne cofanie cyklu po usunięciu notatki.

## Capabilities

### New Capabilities
- `commercial-hive-work-frame`: flaga „używa ramki pracy” w ulu towarowym, cykl sekcji 1–3, wycięcie zapisywane jako notatka z tagiem „Ramka pracy” oraz stan operacyjny ula.

### Modified Capabilities
- `todo-view-issues-navigation`: nowa reguła dla uli towarowych generująca krytyczną pozycję To-Do, gdy sekcja ramki pracy nie była wycinana ponad 7 dni.

## Impact
- Affected specs: `commercial-hive-work-frame` (nowa), `todo-view-issues-navigation` (zmodyfikowana).
- Affected code: `frontend/src/Types/Core.elm` (`Hive`, `Note.tags`, stan formularza), `frontend/src/Types/Decoders.elm` (domyślne wartości pól), `frontend/src/Main.elm` (komunikaty `CutWorkFrameSection`, walidacja, zapis notatki, aktualizacja pól ula), `frontend/src/Views/HiveDetail.elm` (checkbox, panel ramki pracy, chipy tagów), `frontend/src/Todo/Rules.elm` (reguła alertu), `frontend/src/I18n.elm` (PL/EN), `frontend/src/index.js` (porty `jsUpdateHive`/`jsSaveNote`, zapis pól i tagów, stan E2E), testy `frontend/tests/` i `e2e/`.
- Bez zmian: `firestore.rules`, `firestore.indexes.json`, Cloud Functions, publiczne widoki, uliki weselne.
- Wymagane testy: `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`.

## Grill me — założenia do potwierdzenia
Pełne review w `notes_and_questions.md`. Decyzje wymagające potwierdzenia użytkownika przed implementacją (nieblokujące dla szkicu specyfikacji, bo przyjęto warianty odwracalne): data odniesienia pierwszego alertu liczona od włączenia flagi; ręczny wybór sekcji innej niż podpowiadana; alert wyłącznie jako pozycja To-Do `Critical` (bez czerwonego „!” na karcie pasieczyska); minimalne pole `tags` w `Note` zamiast np. samego prefiksu w tekście.
