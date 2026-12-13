# Notatki i pytania — podział I18n na moduły per widok

## Przebieg Grill-me

Sesja prowadzona po polsku. Pytanie decyzyjne zadano pojedynczo, z trzema opcjami i rekomendacją (zgodnie z `openspec/templates/grill-me.md`); odpowiedź użytkownika z 2026-12-12 zapisano jako decyzję potwierdzoną nr 1. Pozostałe decyzje poniżej są projektowymi wyborami agenta (nie zmieniają zachowania, więc spec ich nie blokuje) — oznaczono je jawnie.

**Pytanie 1 — Kształt API po podziale I18n.** Jeden płaski rekord `Translations` (146 pól) + monolit `localizeText` (~298 gałęzi) trafia dziś do każdego widoku; kształt API decyduje o sygnaturach ~22 widoków i o tym, czy podział daje widokom realną własność tekstów.

- A. Plastry zagnieżdżone per widok + fasada-kompozytor (`translationsFor` składa plastry, widok przyjmuje tylko swój plaster; wywołania `t.localize`/`t.<pole>` w widoku bez zmian). Realna własność per widok, kompilator prowadzi migrację; koszt: zmiana sygnatur widoków i dyspozytora w `Main`.
- B. Płaskie `Translations` bez zmian typu, wartości składane z modułów per widok pole-po-polu w fasadzie. Mniejszy diff w widokach, ale każdy widok nadal zależy od całego rekordu, a kompozytor listuje 146 pól.
- C. Tylko fizyczny podział pliku przy 100% dawnym API (globalne `t.localize` próbujące lokalizatory per widok). Najniższe ryzyko, ale brak węższych zależności — podział głównie kosmetyczny.

**Rekomendacja: A** — jedyna opcja, w której „moduł per widok” jest prawdą architektoniczną, a nie tylko organizacją plików; migracja mechaniczna (treść widoków bez zmian), kompilator wymusza kompletność.

Odpowiedź użytkownika: **A** (potwierdzone 2026-12-12).

## Decyzje (potwierdzone)

1. **Kształt API: plastry zagnieżdżone + fasada-kompozytor** — jak opcja A powyżej (decyzja nr 1 w `proposal.md`). Odrzucono B (brak węższych zależności, rozwlekły kompozytor) i C (podział kosmetyczny bez własności widoków).

## Decyzje projektu (agent, nieblokujące utworzenia zmiany)

2. **Plaster tylko dla widoków o istotnym zasobie** (próg ≥5 pól typowanych lub ≥15 literali `localize`): `hiveDetail`, `modals`, `ulikDetail`, `matingApiary`, `commercialHives`, `settings`, `apiaryList`; reszta widoków używa plastra `common`. Uzasadnienie: plaster dla `Todo` (1 pole, 1 literal) byłby pustą skorupą. Spec dopuszcza `common` dla małych widoków, więc zmiana progu nie wymaga zmiany specyfikacji.
3. **Faza 9 `refactor-main-module-split` zastąpiona tą zmianą** — podział per język (`Polish`/`English`) i per widok wzajemnie się wykluczają jako organizacja tego samego pliku; zadanie 0.1 aktualizuje tamtą zmianę przed startem implementacji. Faza 9 nie była rozpoczęta (kod: `frontend/src/I18n.elm` nadal monolit).
4. **Fallback plaster → Common → Errors w fasadzie, każda gałąź błędu ma jednego właściciela (`Errors`)** — patrz `design.md` D1/D3. Alternatywa (import `Common` w każdym module widoku) odrzucona jako sprzężenie plastrów wzajemnie zamiast z fasadą.
5. **Nazwy modułów po angielsku za wzorem modułów domenowych** (`MatingApiary` dla `Views/Trutowisko.elm`, `CommercialHives` dla `Views/PasieczyskoTowarowe.elm`) — mapowanie w `design.md` D5; kosmetyka, nieblokująca.

## Fakty ustalone z kodu (AI-resolvable)

- `frontend/src/I18n.elm` ma 608 linii: alias `Translations` (6–154; pole `localize` + 145 pól typowanych — pomiar skryptowy listy pól aliasu), `translationsFor` (156–163, dwa jednolinijkowe rekordy PL/EN), `localizeText` (165–471, ~298 gałęzi EN), `translatePolishError*`/`translateErrorPrefix` (474–604), `allTranslationValues` (606–608). Źródło: `frontend/src/I18n.elm`.
- Konsumentami `Translations` są `Main.elm` (import wprost; `translationsFor` w handlerze zapotrzebowania ~4149 i dyspozytorze widoku ~5545) oraz moduły `Views/*.elm` (sygnatury `Translations -> Model -> Html Msg`, miejscami z dodatkowymi argumentami). Źródło: `frontend/src/Main.elm`, `frontend/src/Views/*.elm`.
- Użycie per plik widoku (skan `t.<pole>` i literali `t.localize "…"` po `frontend/src/**/*.elm`, 2026-12-12): `HiveDetail` 147 literali, `Modals` 109, `UlikDetail` 82, `Trutowisko` 42 literali i 18 pól, `Settings` 57 pól typowanych, `ApiaryList` 22 pola, `PasieczyskoTowarowe` 20 literali; 104 z 145 pól typowanych jest używanych, 41 nie (m.in. wszystkie `varroa*`, `blad*`/`wynik*`, `directory*`). Źródło: skan repo; pełna mapa w `design.md` D4/D5.
- Testy: `frontend/tests/LanguageTest.elm` sprawdza kompletność PL/EN przez `allTranslationValues (translationsFor …)`; `frontend/tests/TrutowiskoTest.elm` używa `translationsFor PL/EN`. Źródło: `frontend/tests/*.elm`.
- Faza 9 zmiany `refactor-main-module-split` planuje podział `I18n.elm` → `I18n/{Translations,Polish,English,Errors}.elm` przy identycznym API fasady — niezaimplementowana, więc zastąpienie nie wymaga migracji kodu. Źródło: `openspec/changes/refactor-main-module-split/{proposal,design,tasks}.md`, `specs/main-module-refactor/spec.md`; kod nadal monolit.
- Żadna istniejąca specyfikacja w `openspec/specs/` nie narzuca kształtu modułu `I18n` poza wymaganiem kompletności tłumaczeń PL/EN w `settings-and-user` („I18n Translation Module”), które zmiana zachowuje 1:1. Źródło: `openspec/specs/settings-and-user/spec.md`.

## Otwarte pytania

Brak pytań blokujących. Kwestie do rozstrzygnięcia przy implementacji (właściciel: realizujący zmianę, żadna nie blokuje specyfikacji):

1. **Martwe lub czysto dynamiczne literale `localizeText`** (gałęzie bez żadnego wywołania `t.localize` w widokach): inwentaryzacja (zadanie 0.2) przydziela je właścicielowi semantycznemu i odnotowuje; spec wymaga wyłącznie, że żaden literal nie zniknie. **Nie blokuje.**
2. **Termin startu względem `refactor-model-by-views` i zmian funkcjonalnych edytujących `Views/*`:** rekomendacja — sekwencyjnie (najpierw zmiana funkcjonalna, plaster przejmuje nowy kod), nie równolegle na tych samych plikach. Wpływ: ryzyko konfliktów merge. **Nie blokuje zapisania specyfikacji; blokuje praktyczny start równoległych prac na tych samych widokach.**

## Pominięte obszary checklisty i uzasadnienie

- **Zachowanie produktu i przepływ użytkownika:** celowo bez zmian; zgodność wymuszają niezmienione wymagania specyfikacji funkcjonalnych oraz niezmienione scenariusze E2E (PL i EN) jako bramki per faza.
- **Model danych oraz Cloud Firestore:** zmiana dotyczy wyłącznie pamięci przeglądarki po stronie Elm; brak nowych kolekcji, pól, reguł i indeksów — `make rules_test` niewymagany, dopóki faza nie dotknie `firestore.rules` (nie powinna).
- **Uprawnienia i bezpieczeństwo:** język interfejsu nie wpływa na autoryzację; brak zmian w regułach, allowliście ani payloadach portów.
- **Przypadki brzegowe i stany błędów:** zachowane przez 1:1 przeniesienie `translatePolishError*` i test równoważności na korpusie literali (zadanie 9.2); jedyny nowy stan pośredni (część plastrów jeszcze płasko w fasadzie) jest wewnętrzny dla fazy i nieosiągalny przy zielonych bramkach.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** refactor nie dotyka service workera, cache, layoutu ani klas; istniejące E2E responsywne i motywu pokrywają regresję.
- **Wydajność oraz koszt odczytów i zapisów:** liczba wywołań portów bez zmian; różnica wyłącznie w organizacji rekordów w pamięci (łańcuch fallbacków to co najwyżej 3 wywołania `case` na napis).
- **Testy i kryteria akceptacji:** ujęte w scenariuszach `spec.md` i bramkach w `tasks.md` (inwentarz skryptowy, `make elm_test`, `make e2e_test`, `make all_test`).

## Definition of done (Grill me)

- Każde wymaganie ma co najmniej jeden scenariusz `#### Scenario:` z WHEN/THEN/AND — tak (5 wymagań, 10 scenariuszy).
- Brak sprzeczności z istniejącymi specyfikacjami — tak, z jedną jawnie zarządzaną kolizją: faza 9 `refactor-main-module-split` zastępowana tą zmianą zadaniem 0.1; wymaganie kompletności tłumaczeń w `settings-and-user` zachowane bez zmian.
- Wszystkie pytania rozstrzygnięte albo jawnie oznaczone jako nieblokujące z właścicielem i wpływem — tak (pytania 1–2 powyżej, żadne blokujące).
- Każdy pominięty obszar checklisty ma uzasadnienie — tak (sekcja powyżej).
- `make test_openspec` przechodzi w trybie strict — tak (71/71, po skróceniu opisu wymagania przekraczającego limit 500 znaków).
- `#TO_REVIEW` zdjęty ze `spec.md` dopiero po spełnieniu powyższych warunków — świadomie go nie dodano, bo wymagania są testowalne i kompletne; decyzję zastępczą o kształcie API potwierdzono z użytkownikiem zamiast blokować specyfikację.
