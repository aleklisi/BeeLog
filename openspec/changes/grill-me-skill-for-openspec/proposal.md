# Proposal

## Why
Przy tworzeniu kolejnych specyfikacji OpenSpec dla aplikacji BeeLog ogólny opis pomysłu często kryje niejednoznaczności dotyczące zachowania w terenie (PWA, NFC, tryb ciemny `dark:`), modelu danych w Elm i Cloud Firestore, reguł bezpieczeństwa, przypadków brzegowych oraz kosztu odczytów/zapisów. Brak wymuszonego procesu przepytywania prowadzi do specyfikacji, które formalnie przechodzą `openspec validate`, ale w praktyce wymagają wielu poprawek podczas implementacji.

Zastosowanie stałego, obowiązkowego podejścia „Grill me” — dociekliwego kwestionowania założeń i zadawania trudnych pytań przed zamknięciem specyfikacji — poprawia jakość wymagań, ogranicza liczbę poprawek w trakcie wdrożenia i daje jednoznaczny zapis, dlaczego podjęto określone decyzje.

## What Changes
- Dodanie obowiązkowej reguły „Grill me” do `AGENTS.md` (jako reguła repozytorium, nie zmiana kodu aplikacji) — egzekwowanej przy każdym nowym lub istotnie zmienianym OpenSpecu.
- Dodanie szablonu `openspec/templates/grill-me.md`, który opisuje przebieg sesji „Grill me”, listę obszarów do przepytania, format pytań i sposób zapisywania decyzji.
- Zdefiniowanie ośmiu kroków procesu: analiza kodu i specyfikacji, lista niejednoznaczności, pytania pojedynczo z opcjami i rekomendacją, zapis decyzji, rozstrzygnięcie otwartych pytań, zdjęcie `#TO_REVIEW`, walidacja `make test_openspec`, definition of done.
- Rozdzielenie pytań na te, na które agent AI odpowiada samodzielnie z kodu/specyfikacji, oraz te, które wymagają decyzji użytkownika (produkt, priorytet, UX).
- Uzależnienie głębokości sesji od rozmiaru zmiany przy zachowaniu minimalnego, stałego zestawu obszarów (zachowanie produktu, model danych/Firestore, uprawnienia/bezpieczeństwo, przypadki brzegowe, offline/mobile/tryb ciemny, wydajność/koszt, testy).
- Zdefiniowanie warunków, po których wolno zdjąć znacznik `#TO_REVIEW` ze specyfikacji.
- Brak zmian w kodzie aplikacji — zmiana dotyczy wyłącznie dokumentacji procesu, szablonu i reguły repozytorium.

## Decisions

1. **Forma implementacji:** reguła obowiązkowa w `AGENTS.md` + reużywalny szablon `openspec/templates/grill-me.md`. Nie tworzymy zależności od `.opencode/skills/`; jeżeli repozytorium w przyszłości będzie wspierać skille, reguła może wskazać skill jako dodatkowe wsparcie, ale proces musi działać bez niego.
2. **Zakres stosowania:** każdy nowy OpenSpec oraz każda istotna zmiana istniejącego OpenSpeca — zarówno w `openspec/changes/`, jak i w głównych specyfikacjach `openspec/specs/` (nowe wymagania, zmiana zachowania, modelu danych, uprawnień lub zakresu). Drobne poprawki literówek i formatowania są wyłączone.
3. **Kolejność procesu (8 kroków):**
   1. Przeczytaj kod, istniejące specyfikacje OpenSpec, `README.md`, `AGENTS.md` i powiązane zmiany.
   2. Wypisz niejednoznaczności, założenia i ryzyka, zanim padnie pierwsze pytanie.
   3. Zadawaj **jedno pytanie naraz**, z 3–5 konkretnymi opcjami i wyraźnie oznaczoną rekomendacją.
   4. Zapisuj każdą potwierdzoną decyzję w `proposal.md` (sekcja `## Decisions`), `spec.md` i `notes_and_questions.md`.
   5. Rozstrzygnij wszystkie otwarte pytania albo oznacz je jawnie jako otwarte (właściciel decyzji, wpływ, blokada).
   6. Zdejmij `#TO_REVIEW` dopiero, gdy specyfikacja spełnia definition of done.
   7. Uruchom `make test_openspec` i doprowadź walidację do stanu zielonego.
   8. Potwierdź definition of done i krótko podsumuj decyzje oraz pozostałe ryzyka.
4. **Format pytania:** numer pytania, krótki kontekst (dlaczego to ważne), 3–5 opcji oznaczonych literami, rekomendacja z uzasadnieniem oraz skutki uboczne każdej opcji. Pytania zadajemy po polsku, chyba że użytkownik poprosi o inny język.
5. **Jedno pytanie naraz:** domyślnie nie zadajemy listy pytań w jednej wiadomości. Dopuszczalne jest zadanie kilku pytań w partii wyłącznie na wyraźną prośbę użytkownika; wtedy każde pytanie zachowuje własne opcje i rekomendację.
6. **Podział pytań:**
   - **Pytania AI-resolvable** — fakty o kodzie, modelu danych, istniejących specyfikacjach, konfiguracji, testach. Agent weryfikuje je samodzielnie w repozytorium i zapisuje wynik jako decyzję/fakt, nie zawraca nimi użytkownika.
   - **Pytania decyzyjne** — produkt, priorytet, UX, zakres, akceptowalny koszt, polityka bezpieczeństwa. Wymagają odpowiedzi użytkownika; agent przedstawia opcje i rekomendację, ale nie podejmuje decyzji za użytkownika bez wyraźnego upoważnienia.
7. **Zakres tematyczny:** głębokość zależy od rozmiaru zmiany (drobna zmiana — skrócona lista; duża — pełna sesja), ale minimalny zestaw obszarów jest stały: zachowanie produktu i przepływ użytkownika, model danych i Cloud Firestore, uprawnienia i bezpieczeństwo, przypadki brzegowe i stany błędów, offline/PWA/mobile/tryb ciemny `dark:`, wydajność i koszt odczytów/zapisów, testy i kryteria akceptacji.
8. **Zapis decyzji:** każda decyzja trafia do `proposal.md` jako ponumerowany punkt w `## Decisions`, do `spec.md` jako testowalne wymaganie/scenariusz, a do `notes_and_questions.md` jako wpis w sekcji „Decyzje (potwierdzone)”. Jedno źródło prawdy dla wymagań to `spec.md`; proposal i notatki nie mogą być z nim sprzeczne.
9. **Otwarte pytania:** pytanie może pozostać otwarte tylko wtedy, gdy ma wskazanego właściciela decyzji, opis wpływu na implementację i informację, czy blokuje zdjęcie `#TO_REVIEW`. Pytania nieblokujące mogą pozostać otwarte; pytania blokujące uniemożliwiają uznanie specyfikacji za gotową.
10. **Warunek zdjęcia `#TO_REVIEW`:** specyfikacja ma wszystkie wymagania w formacie `### Requirement:` z co najmniej jednym scenariuszem `#### Scenario:` (**WHEN**/**THEN**/**AND**), brak sprzeczności z istniejącymi specyfikacjami, rozstrzygnięte lub jawnie oznaczone pytania, komplet decyzji w proposal/spec/notes oraz zielone `make test_openspec`.
11. **Zakres plików:** zmiana dotyczy `AGENTS.md`, `openspec/templates/grill-me.md`, dokumentacji procesu i plików zmiany OpenSpec. Nie zmienia kodu Elm, reguł Firestore, konfiguracji Firebase ani testów aplikacji.
12. **Testy:** jedynym wymaganym testem jest `make test_openspec`; proces „Grill me” nie dodaje nowych testów automatycznych, ponieważ dotyczy dokumentacji i sposobu pracy.
13. **Egzekwowanie:** reguła obowiązuje jako procedura pracy, ale nie jest blokadą CI; walidator `make test_openspec` nie próbuje wykrywać, czy odbyła się rozmowa.
14. **CLI:** użycie szablonu jest ręczne; zmiana nie rozszerza CLI OpenSpec.
15. **Dziennik sesji:** wpisy z datami są opcjonalne i służą wyłącznie długim sesjom lub przeglądom z wieloma decyzjami.

## Capabilities

### New Capabilities

- `grill-me-skill-for-openspec`: A repeatable requirements-review procedure for OpenSpec changes.

### Modified Capabilities

None.

## Impact
- Affected specs: `grill-me-skill-for-openspec`
- Affected code: `AGENTS.md` (nowa sekcja reguły „Grill me”), `openspec/templates/grill-me.md` (nowy szablon), pliki zmian OpenSpec (`proposal.md`, `spec.md`, `notes_and_questions.md`), walidacja `make test_openspec`.
- Poza zakresem: kod aplikacji Elm, `firestore.rules`, konfiguracja Firebase/Vite, testy `make elm_test` i `make e2e_test`, `CHANGELOG.md` w ramach samej zmiany dokumentacyjnej (wpis zgodnie z regułą repozytorium przy implementacji).

## Pytania i odpowiedzi

- **Czy reguła ma być twardym blokerem w CI?** Obecnie nie — `make test_openspec` waliduje strukturę, ale nie sprawdza, czy sesja „Grill me” się odbyła. Właściciel: zespół. Wpływ: brak automatyzacji egzekwowania procesu; zależy od dobrowolnego stosowania reguły. Status: nieblokujące.
- **Czy szablon ma być generowany przez CLI OpenSpec?** Poza zakresem tej zmiany — nie modyfikujemy CLI. Właściciel: zespół. Wpływ: szablon kopiowany ręcznie lub przez agenta. Status: nieblokujące.
- **Czy prowadzić dziennik sesji z datami w `notes_and_questions.md`?** Rekomendacja: tak, opcjonalnie, gdy sesja jest długa lub decyzje są liczne. Właściciel: autor zmiany. Wpływ: większa trasowalność, nieco dłuższe notatki. Status: nieblokujące.

## Przyjęte rozstrzygnięcia

- Reguła nie jest blokadą CI w tej zmianie; obowiązuje jako procedura pracy, a `make test_openspec` waliduje artefakty.
- Szablon jest używany ręcznie; CLI OpenSpec nie jest modyfikowane.
- Dziennik z datami jest opcjonalny dla długich sesji lub wielu decyzji.
