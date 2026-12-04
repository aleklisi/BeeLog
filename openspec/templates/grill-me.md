# Grill me — OpenSpec review

## Cel sesji

Krytycznie sprawdź założenia, luki i ryzyka wymagań, zanim OpenSpec zostanie uznany za gotowy do implementacji. Sesja jest obowiązkową procedurą pracy, nie blokadą CI.

## Kiedy stosować

Stosuj dla każdego nowego OpenSpeca oraz każdej istotnej zmiany istniejącej propozycji lub specyfikacji w `openspec/changes/` i `openspec/specs/`, która zmienia zachowanie produktu, model danych, uprawnienia lub zakres funkcji. Zmiany ograniczone do literówek, formatowania lub komentarzy bez wpływu na wymagania są wyłączone; jawnie potwierdź ten zakres.

## Krok po kroku

1. Przeczytaj kod, istniejące specyfikacje OpenSpec, `README.md`, `AGENTS.md` i powiązane zmiany. Sprawdź fakty w repozytorium przed pytaniem o nie użytkownika.
2. Wypisz niejednoznaczności, założenia i ryzyka przed zadaniem pierwszego pytania.
3. Zadawaj pytania decyzyjne pojedynczo, z konkretnymi opcjami, rekomendacją i skutkami każdej opcji. Zadaj kilka w partii tylko na wyraźną prośbę użytkownika.
4. Zapisuj potwierdzone decyzje w `proposal.md` (`## Decisions`), odzwierciedlaj wymagania w `spec.md` i zapisuj decyzje w `notes_and_questions.md`.
5. Rozstrzygnij pytania albo jawnie zapisz każde otwarte pytanie z właścicielem, wpływem na implementację i informacją, czy blokuje zdjęcie `#TO_REVIEW`. Pytania blokujące pozostawiają specyfikację do przeglądu.
6. Zdejmij `#TO_REVIEW` ze `spec.md` dopiero po spełnieniu definition of done.
7. Uruchom `make test_openspec` i doprowadź walidację do stanu zielonego.
8. Potwierdź definition of done i podsumuj decyzje oraz pozostałe ryzyka.

## Obszary do przepytania

Oceń każdy obszar. Głębokość zależy od rozmiaru i ryzyka zmiany; nie pomijaj obszaru bez uzasadnienia w `notes_and_questions.md`.

- Zachowanie produktu i przepływ użytkownika.
- Model danych oraz Cloud Firestore.
- Uprawnienia i bezpieczeństwo.
- Przypadki brzegowe i stany błędów.
- Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`).
- Wydajność oraz koszt odczytów i zapisów.
- Testy i kryteria akceptacji.

## Format pytania

Pytania zadawaj po polsku, chyba że użytkownik poprosi o inny język. Każde pytanie decyzyjne zawiera:

1. Numer i krótki kontekst wyjaśniający, dlaczego decyzja ma znaczenie.
2. Od 3 do 5 konkretnych opcji oznaczonych literami.
3. Wyraźnie oznaczoną rekomendację i krótkie uzasadnienie.
4. Skutki uboczne każdej opcji dla implementacji, testów, UX lub kosztu.

## Klasyfikacja pytań

- **AI-resolvable:** fakty możliwe do ustalenia z kodu, konfiguracji lub specyfikacji. Agent weryfikuje je samodzielnie i zapisuje jako fakt wraz ze źródłem: ścieżką pliku, nazwą specyfikacji lub wskazaniem zachowania w kodzie. Nie pyta o nie użytkownika.
- **Decyzyjne:** produkt, priorytet, UX, zakres, akceptowalny koszt lub polityka bezpieczeństwa. Agent przedstawia opcje i rekomendację; decyzję podejmuje użytkownik. Zastępczy wybór agenta jest dopuszczalny tylko po jawnym upoważnieniu i musi być oznaczony jako wymagający późniejszej weryfikacji.

## Zapis decyzji

- Każdą potwierdzoną decyzję dopisz jako ponumerowany punkt w `proposal.md` pod `## Decisions`.
- Odzwierciedl jej skutek w testowalnym wymaganiu lub scenariuszu `spec.md` oraz w sekcji „Decyzje (potwierdzone)” pliku `notes_and_questions.md`.
- `spec.md` jest źródłem prawdy dla wymagań. Utrzymuj dokumenty spójne; przy zmianie decyzji oznacz poprzednią jako zastąpioną zamiast usuwać historię.
- Otwarte pytania zapisz w `notes_and_questions.md` wraz z właścicielem, wpływem i statusem blokady. Fakty AI-resolvable również wymagają źródła.

## Definition of done

- Każde wymaganie jest testowalne i ma co najmniej jeden scenariusz `#### Scenario:` z warunkami **WHEN**/**THEN**/**AND**.
- Nie ma sprzeczności z istniejącymi specyfikacjami; decyzje są spójne w proposal, spec i notatkach.
- Wszystkie pytania są rozstrzygnięte albo jawnie oznaczone jako nieblokujące z właścicielem i wpływem. Nie ma otwartego pytania blokującego.
- Każdy pominięty obszar z checklisty ma uzasadnienie w notatkach.
- `make test_openspec` przechodzi w trybie strict.
- `#TO_REVIEW` jest zdjęty ze `spec.md` dopiero po spełnieniu powyższych warunków.

## Przykład pytania

**Pytanie 1 — Kiedy zapisywać zmianę?** Nowy zapis Firestore wpływa na synchronizację offline i koszt, dlatego wybór zmienia zachowanie aplikacji.

- A. Zapisywać natychmiast po każdej zmianie; prosty przepływ, więcej zapisów i konfliktów.
- B. Zapisywać po zatwierdzeniu formularza; mniej zapisów, zmiany pozostają lokalne do zatwierdzenia.
- C. Grupować zmiany i synchronizować okresowo; mniej operacji sieciowych, większa złożoność i opóźnienie.

**Rekomendacja: B** — odpowiada istniejącemu przepływowi formularzy i ogranicza niezamierzone zapisy. Wybierz A, jeśli priorytetem jest natychmiastowa synchronizacja, albo C, jeśli priorytetem jest redukcja operacji.
