# Notatki i pytania — zasada „Grill me” dla OpenSpec

## Decyzje (potwierdzone)

- **Forma:** obowiązkowa reguła w `AGENTS.md` + reużywalny szablon `openspec/templates/grill-me.md`. Bez zależności od `.opencode/skills/`; skill może być opcjonalnym wsparciem w przyszłości.
- **Zakres:** każdy nowy OpenSpec i każda istotna zmiana istniejącego OpenSpeca, w `openspec/changes/` oraz w głównych specyfikacjach `openspec/specs/`. Wyłączone są literówki, formatowanie i komentarze bez wpływu na wymagania.
- **Kolejność:** osiem kroków — analiza kodu/specyfikacji, lista niejednoznaczności, pytania pojedynczo, zapis decyzji, rozstrzygnięcie pytań, zdjęcie `#TO_REVIEW`, `make test_openspec`, definition of done.
- **Format pytania:** kontekst + 3–5 opcji + rekomendacja + skutki uboczne każdej opcji. Język polski, chyba że użytkownik poprosi inaczej.
- **Rytm:** jedno pytanie naraz; pytania w partii tylko na wyraźną prośbę użytkownika.
- **Klasyfikacja:** pytania AI-resolvable (fakty z kodu/specyfikacji) agent rozstrzyga sam i zapisuje źródło; pytania decyzyjne (produkt, priorytet, UX, zakres, koszt, bezpieczeństwo) wymagają odpowiedzi użytkownika.
- **Decyzje zastępcze:** dopuszczalne tylko po jawnym upoważnieniu użytkownika; muszą być oznaczone jako podlegające późniejszej weryfikacji.
- **Obszary minimalne:** zachowanie produktu, model danych/Firestore, uprawnienia/bezpieczeństwo, przypadki brzegowe i błędy, offline/PWA/mobile/`dark:`, wydajność/koszt odczytów i zapisów, testy/kryteria akceptacji. Głębokość proporcjonalna do rozmiaru zmiany; pominięcie obszaru wymaga uzasadnienia w notatkach.
- **Zapis decyzji:** `proposal.md` → `## Decisions` (numerowane), `spec.md` → wymaganie/scenariusz, `notes_and_questions.md` → lista decyzji. `spec.md` jest źródłem prawdy dla wymagań.
- **Otwarte pytania:** tylko jawnie oznaczone, z właścicielem, wpływem i statusem blokady. Pytanie blokujące trzyma `#TO_REVIEW`.
- **Zdjęcie `#TO_REVIEW`:** dopiero po spełnieniu definition of done i zielonym `make test_openspec`.
- **Zakres plików:** `AGENTS.md`, `openspec/templates/grill-me.md`, pliki zmiany OpenSpec. Bez kodu Elm, `firestore.rules`, konfiguracji Firebase/Vite i testów aplikacji.
- **Testy:** wyłącznie `make test_openspec`; bez nowych testów automatycznych dla procesu dokumentacyjnego.
- **Egzekwowanie:** reguła jest obowiązkową procedurą pracy, ale nie blokadą CI; `make test_openspec` waliduje strukturę artefaktów.
- **Użycie szablonu:** ręczne, bez modyfikacji CLI OpenSpec.
- **Dziennik sesji:** opcjonalny dla długich sesji lub wielu decyzji.

## Pytania rozstrzygnięte

- **Czy reguła ma być twardym blokerem w CI?** Obecnie nie — `make test_openspec` waliduje strukturę, ale nie sprawdza, czy sesja „Grill me” się odbyła. Właściciel: zespół. Wpływ: brak automatyzacji egzekwowania procesu; zależy od dobrowolnego stosowania reguły. Status: nieblokujące.
- **Czy szablon ma być generowany przez CLI OpenSpec?** Poza zakresem tej zmiany — nie modyfikujemy CLI. Właściciel: zespół. Wpływ: szablon kopiowany ręcznie lub przez agenta. Status: nieblokujące.
- **Czy prowadzić dziennik sesji z datami w `notes_and_questions.md`?** Rekomendacja: tak, opcjonalnie, gdy sesja jest długa lub decyzje są liczne. Właściciel: autor zmiany. Wpływ: większa trasowalność, nieco dłuższe notatki. Status: nieblokujące.

## Przyjęte rozstrzygnięcia

- Reguła nie jest blokadą CI w tej zmianie; obowiązuje jako procedura pracy, a `make test_openspec` waliduje artefakty.
- Szablon jest używany ręcznie; CLI OpenSpec nie jest modyfikowane.
- Dziennik z datami jest opcjonalny dla długich sesji lub wielu decyzji.

## Uwagi implementacyjne

- **Etap:** to jest specyfikacja zmiany — `AGENTS.md` i `openspec/templates/grill-me.md` powstają dopiero podczas implementacji, nie w ramach przygotowania specyfikacji.
- W `AGENTS.md` dodać zwięzłą sekcję (np. „OpenSpec — Grill me”) z odesłaniem do `openspec/templates/grill-me.md`, bez kopiowania całej procedury.
- Szablon `openspec/templates/grill-me.md` powinien zawierać sekcje: Cel, Kiedy stosować, Krok po kroku, Obszary do przepytania, Format pytania, Klasyfikacja pytań, Zapis decyzji, Definition of done, Przykład pytania.
- `openspec/templates/` leży poza `openspec/specs/` i `openspec/changes/`, więc `openspec validate --all --strict` go nie waliduje; nie dodawać tam plików `spec.md`.
- W pytaniach AI-resolvable zawsze podawać źródło: ścieżkę pliku, nazwę specyfikacji lub fragment kodu, aby decyzję można było zweryfikować.
- Przy zmianie wcześniejszej decyzji oznaczać ją jako zastąpioną (data + numer nowej decyzji), zamiast usuwać historię.
- Definition of done: komplet wymagań ze scenariuszami, brak sprzeczności, pytania rozstrzygnięte lub jawnie nieblokujące, decyzje w trzech dokumentach, zielone `make test_openspec`, zdjęty `#TO_REVIEW`.
- Nie dodawać `#TO_REVIEW` do `proposal.md` ani `notes_and_questions.md` — znacznik dotyczy wyłącznie `spec.md`.
