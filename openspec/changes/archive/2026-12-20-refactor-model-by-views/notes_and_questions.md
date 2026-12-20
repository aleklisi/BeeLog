# Notatki i pytania — refactor modelu według widoków

## Przebieg Grill-me

Sesja prowadzona po polsku, pytania decyzyjne zadawane pojedynczo z opcjami i rekomendacją (zgodnie z `openspec/templates/grill-me.md`). Odpowiedzi użytkownika z 2026-12-11 zapisano jako decyzje potwierdzone nr 1–3 poniżej.

## Decyzje (potwierdzone)

1. **Głębokość refaktoru: plastry zagnieżdżone** — `Model` pozostaje jednym rekordem-kompozycją; nazwy plastrów `shell`/`data`/`config` + per widok/obszar; widoki nadal przyjmują cały `Model`; `Msg` bez zmian. Odrzucono: (a) podmodele TEA per widok z własnym `Msg` i `Html.map` — pełna izolacja, ale przebudowa `update`/widoków/testów i sprzeczność z decyzją 4 zmiany `refactor-main-module-split`; (b) kosmetyczne pogrupowanie kolejnością pól bez zagnieżdżenia — zerowy koszt, ale brak realnej granicy własności.
2. **Dane współdzielone: wspólny plaster `data`** — jeden kanoniczny cache (`apiaries`, `hives`, `uliki`, `notes`, `notesByHive`, `queenRearingData` + flagi) czytany przez wszystkie widoki. Odrzucono kopie per widok (ryzyko desynchronizacji wbrew `cross-view-data-sync`) oraz pozostawienie danych płasko na górze (słabsza granica).
3. **Relacja do `refactor-main-module-split`: po jej fazach 0–3** — najpierw `Ports`/`Views`/`Update`/helpery, potem plastry. Odrzucono refactor modelu przed splitem (prace w 7130-liniowym `Main` równolegle z aktywnymi zmianami) i pełną niezależność dopiero po całym splicie (zbędne oczekiwanie; fazy 5–11 splitu są niezależne).

## Decyzje projektu (agent, nieblokujące utworzenia zmiany)

4. **Nazwy pól wewnątrz plastrów bez zmian** w tej migracji (np. `model.performance.performanceTab`) — mechaniczna mechaniczna podmiana, kompilator pilnuje kompletności; skracanie prefiksów to osobna kosmetyka poza zakresem. Spec dopuszcza obie formy, więc zmiana decyzji nie wymaga zmiany specyfikacji.
5. **Typy plastrów w `Types/Core.elm`** do czasu fazy 11 splitu `Types/Core` — brak nowych cykli importów, żadnych wymuszonych migracji importów.
6. **Modale/formularze należą do widoku inicjującego operację**, nie do agregatora `modalsView` — inaczej plaster „modale” byłby workiem bez właściciela (dziś ~40 pól formularzy jest używanych niemal wyłącznie przez `Main` i jeden widok, zob. fakty).

## Fakty ustalone z kodu (AI-resolvable)

- `Model` w `frontend/src/Types/Core.elm:285-453` ma **167 pól** (pomiar: lista pól aliasu `Model`); jeden literał konstrukcyjny w `init` (`frontend/src/Main.elm:136-~320`), ~258 aktualizacji `{ model | … }` w `frontend/src/Main.elm`. Źródło: `Types/Core.elm`, `grep -c "{ model |"`.
- Dyspozytor `view` (`Main.elm:5438-5535`) rozgałęzia po `authState`/`viewState` (18 konstruktorów `ViewState`, `Types/Core.elm:230`) i dla zalogowanego użytkownika woła widoki z sygnaturami `Translations -> Model -> Html Msg` (miejscami + `User`/rekord info), np. `Views/ApiaryList.elm:15`, `Views/HiveDetail.elm:15`, `Views/QueenRearing.elm:17`. Źródło: `frontend/src/Main.elm`, `frontend/src/Views/*.elm`.
- Pola efemeryczne są faktycznie per-widokowe: np. `performance*` czytają tylko `Main` i `Views/Performance.elm`; `zapotrzebowanie*` tylko `Main` i `Views/Trutowisko.elm`; `workFrame*`/`noteTag*` tylko `Main` i `Views/HiveDetail.elm`; pola formularzy pasiek/uli/ulików i flagi modali w większości tylko `Main` (renderuje je `modalsView`, po splicie `Views/Modals`). Źródło: skan użyć `model.<pole>` po `frontend/src/**/*.elm`.
- Pola konfiguracji mają odwrotną charakterystykę: `frameTypes`, `breedLines`, `enable*`, czasy hodowli i dane Trello edytuje widok ustawień (`Views/Settings.elm`), ale czytają je m.in. `Views/ApiaryList.elm`, `Views/HiveDetail.elm`, `Views/UlikDetail.elm`, `Views/QueenAvailability.elm`, `QueenRearing/Domain.elm` — stąd plaster `config` jako udokumentowany wyjątek przekrojowy. Źródło: ten sam skan użyć.
- `queenRearingData` czytają `Views/QueenRearing.elm`, `Views/QueenAvailability.elm`, `Views/QueenRearingResources.elm`, `Views/Performance.elm` i `Todo/Rules.elm` (przez `refreshTodo` w `Main.elm:469-489`), a `queenRearingLoaded` dodatkowo `Views/Todo.elm` — dlatego oba lądują w `data`, a reszta stanu hodowli w `queenRearing`. Źródło: skan użyć; `Main.elm:469-489`.
- `syncApiaryContents` (`Main.elm:383-466`) świadomie synchronizuje `model.hives`/`model.uliki` do `apiary.hives`/`apiary.uliki` zależnie od bieżącego `viewState` — kanoniczny cache w jednym miejscu jest warunkiem zachowania `cross-view-data-sync`. Źródło: `Main.elm:383-466`, zmiana `cross-view-data-sync`.
- Testy konstruują literały `Model` (m.in. `frontend/tests/WorkFrameTest.elm:58` ustawia `authState`) i importują `init`/`update` z `Main` — migracja plastra musi aktualizować literały testów w tej samej fazie, bez zmiany asercji. Źródło: `frontend/tests/*.elm`.
- Zarchiwizowana zmiana `refactor-main-module-split` zakończyła fazy 0–3; zależność jest spełniona. Faza 11 tego splitu dotyczy rozdzielenia typów do plików domenowych, nie blokuje wcześniejszego zagnieżdżenia Modelu. Źródło: `openspec/changes/refactor-main-module-split/proposal.md`, `specs/main-module-refactor/spec.md`.
- Historyczna kompletność mapy (167 pól na 2026-12-11) została zastąpiona bieżącą walidacją 251 pól z 2026-12-20, opisaną w aktualizacji analizy poniżej. Źródło: `design.md`, sekcja „Mapa pól”.

## Otwarte pytania

Brak pytań blokujących. Kwestie do rozstrzygnięcia przy implementacji (właściciel: użytkownik, żadna nie blokuje utworzenia ani specyfikacji):

1. **Czy skracać nazwy pól wewnątrz plastrów** (np. `performanceTab` → `tab`) w ramach poszczególnych faz, czy zostawić kosmetykę na później? Rekomendacja agenta: zostawić (decyzja 4). Wpływ: wyłącznie czytelność kodu; spec dopuszcza obie formy. **Nie blokuje.**
2. **Czy typy plastrów przenosić do osobnych plików wcześniej niż faza 11 splitu `Types/Core`?** Rekomendacja: nie. Wpływ: organizacja plików typów. **Nie blokuje.**
3. **Zależność od `refactor-main-module-split`**: rozstrzygnięta na podstawie archiwum — fazy 0–3 są zakończone, właściciel: agent implementujący, wpływ: brak blokady migracji.

## Pominięte obszary checklisty i uzasadnienie

- **Zachowanie produktu i przepływ użytkownika:** celowo bez zmian; zgodność wymuszają niezmienione wymagania specyfikacji funkcjonalnych oraz niezmienione scenariusze E2E (bramki per faza).
- **Model danych Cloud Firestore, uprawnienia i bezpieczeństwo:** zmiana dotyczy wyłącznie pamięci przeglądarki po stronie Elm; brak zmian kolekcji, pól, reguł i indeksów — `make rules_test` niewymagany, dopóki faza nie dotknie `firestore.rules`.
- **Offline/PWA i urządzenia mobilne:** refactor nie dotyka service workera, cache ani layoutu; istniejące E2E responsywne pokrywają regresję.
- **Tryb ciemny (`dark:`):** klasy i kolory przenoszone 1:1 wraz z polami; pokryte istniejącymi E2E.
- **Wydajność oraz koszt odczytów i zapisów:** liczba, kolejność i payloady wywołań portów bez zmian; różnica wyłącznie w ścieżkach dostępu w Elm.
- **Przypadki brzegowe i stany błędów:** zachowane przez niezmienione handlery i testy; wszystkie pola są teraz zagnieżdżone w przypisanych plastrach, a przejścia stanu realizują typowane helpery `ModelUpdate`; testy potwierdzają zachowanie użytkownika.
- **Testy i kryteria akceptacji:** ujęte w scenariuszach `spec.md` i bramkach w `tasks.md`.

## Definition of done (Grill me)

- Każde wymaganie ma co najmniej jeden scenariusz `#### Scenario:` z WHEN/THEN/AND — tak (7 wymagań, 11 scenariuszy).
- Brak sprzeczności z istniejącymi specyfikacjami — tak, z jedną jawnie zarządzaną kolizją: zakaz zmian `Model` w zmianie `refactor-main-module-split` znoszony po jej fazach 0–3 zadaniem 0.1; żadna specyfikacja w `openspec/specs/*` nie opisuje kształtu `Model`.
- Wszystkie pytania rozstrzygnięte albo jawnie oznaczone jako nieblokujące z właścicielem i wpływem — tak (pytania 1–3 powyżej, żadne blokujące).
- Każdy pominięty obszar checklisty ma uzasadnienie — tak (sekcja powyżej).
- `make test_openspec` przechodzi w trybie strict — do zweryfikowania po utworzeniu artefaktów (zadanie bieżącego tworzenia zmiany).
- `#TO_REVIEW` zdjęty ze `spec.md` dopiero po spełnieniu powyższych warunków — świadomie go nie dodano, bo wymagania są testowalne i kompletne; decyzje zastępcze zapisano jawnie powyżej zamiast blokować specyfikację.


## Aktualizacja analizy podstanów (2026-12-20)

- Bieżący alias `Model` w `frontend/src/Types/Core.elm` składa się z **15 plastrów**. Weryfikacja skryptowa porównała mapę pól z aliasami slice’ów: 251/251 pól, bez braków i duplikatów. Poprzedni pomiar 167 pól opisuje stan z 2026-12-11 i nie jest już aktualny.
- Proponowany podział obejmuje 15 plastrów. Dodano `commercialHive` (warroza, pyłek, zbiory) oraz `matingApiary` (aktywny podwidok trutowiska), ponieważ są to odrębne widoki z własnymi handlerami (`Views/PasieczyskoTowarowe.elm`, `Views/Trutowisko.elm`, `Update/Varroa.elm`, `Update/Harvest.elm`, `Update/Ulik.elm`).
- `varroaTreatment*`, ocena hodowlana i szybkie akcje pozostają w `hiveDetail` (karta ula). `varroaThresholds` pozostaje w `config`, a pola szkicu progów oraz `newUlikTypeInput` należą do `settings`, bo formularze edytuje `Views/Settings.elm`.
- Pola `apiaries`, `hives`, `uliki`, `notes` i dane hodowli pozostają w jednym kanonicznym `data`; lista/detal przechowują tylko stan efemeryczny. Formularze edycji pasieki (w tym ustawienia pyłku/warrozy pasieki) przypisano `apiaryList`, bo otwiera je operacja na liście pasiek.
- Zależność od splitu Main jest spełniona: `openspec/changes/archive/2026-12-14-refactor-main-module-split/tasks.md` oznacza ukończone fazy 0–3. Nie jest potrzebna modyfikacja archiwalnego change.
- Grill-me: aktualizacje są analizą własności technicznej, bez zmiany zachowania produktu, Firestore, uprawnień, UX ani kosztu odczytów. Nowy wymagany punkt w specyfikacji opisuje właścicieli nowych domen, a scenariusze WHEN/THEN/AND dokumentują oczekiwaną granicę. README sprawdzone względem bieżących plików i konfiguracji — bez zmian; refaktor pozostaje wewnętrzny.
