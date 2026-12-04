# grill-me-skill-for-openspec Specification

## Purpose

Defines a repeatable review procedure for OpenSpec changes. It helps expose unclear assumptions and risks before requirements are considered ready for implementation.

## Requirements

### Requirement: Obowiązkowy proces „Grill me” dla zmian OpenSpec
Przy przygotowywaniu nowego OpenSpeca oraz przy istotnej zmianie istniejącego OpenSpeca — w `openspec/changes/` lub w głównych specyfikacjach `openspec/specs/` — w projekcie **BeeLog** SHALL być przeprowadzana obowiązkowa sesja „Grill me”, czyli krytyczna analiza założeń, luk i ryzyk przed uznaniem specyfikacji za gotową do implementacji. Obowiązek SHALL być zapisany jako reguła repozytorium w `AGENTS.md` i SHALL obowiązywać niezależnie od tego, czy sesję prowadzi człowiek, czy agent AI.

#### Scenario: Nowy pomysł lub nowa specyfikacja OpenSpec
- **WHEN** w repozytorium BeeLog powstaje nowy OpenSpec lub nowa propozycja zmiany
- **THEN** przed zdjęciem znacznika `#TO_REVIEW` przeprowadzana jest sesja „Grill me” obejmująca analizę kodu, istniejących specyfikacji oraz ryzyk
- **AND** wynik sesji jest zapisany w plikach zmiany OpenSpec

#### Scenario: Istotna zmiana istniejącego OpenSpeca
- **WHEN** istniejący OpenSpec zmienia zachowanie produktu, model danych, uprawnienia lub zakres funkcji
- **THEN** sesja „Grill me” jest przeprowadzana ponownie dla zmienionych wymagań
- **AND** decyzje są dopisane do `proposal.md`, `spec.md` i `notes_and_questions.md` bez usuwania wcześniejszych, nadal obowiązujących decyzji

#### Scenario: Zmiana wyłączona z obowiązku
- **WHEN** zmiana ogranicza się do poprawy literówek, formatowania lub komentarzy w dokumentacji, bez wpływu na wymagania i zachowanie
- **THEN** pełna sesja „Grill me” nie jest wymagana
- **AND** autor zmiany jawnie potwierdza, że zmiana nie dotyczy wymagań

---

### Requirement: Rejestracja reguły w AGENTS.md i szablon procesu
Reguła „Grill me” SHALL być opisana w `AGENTS.md` w sposób zwięzły i wykonywalny, a pełny szablon sesji SHALL znajdować się w `openspec/templates/grill-me.md`. Szablon SHALL zawierać: cel sesji, listę obszarów do przepytania, format pytania, sposób klasyfikacji pytań, sposób zapisu decyzji oraz definition of done. Reguła w `AGENTS.md` SHALL wskazywać szablon jako źródło szczegółów, aby nie duplikować długiej procedury.

#### Scenario: Agent rozpoczyna pracę nad OpenSpecem
- **WHEN** agent AI otwiera `AGENTS.md` przed przygotowaniem lub modyfikacją OpenSpeca
- **THEN** znajduje obowiązkową regułę „Grill me” wraz ze wskazaniem szablonu `openspec/templates/grill-me.md`
- **AND** reguła jest na tyle konkretna, że pozwala wykonać proces bez dodatkowych instrukcji

#### Scenario: Brak zależności od katalogu skilli
- **WHEN** repozytorium nie posiada katalogu `.opencode/skills/` lub dany skill nie jest dostępny
- **THEN** proces „Grill me” nadal działa na podstawie reguły w `AGENTS.md` i szablonu w `openspec/templates/grill-me.md`
- **AND** ewentualne wsparcie skilla jest opcjonalne i nie jest warunkiem wykonania procesu

#### Scenario: Szablon nie jest traktowany jako specyfikacja
- **WHEN** uruchamiana jest walidacja `make test_openspec`
- **THEN** plik `openspec/templates/grill-me.md` nie jest walidowany jako specyfikacja ani jako zmiana
- **AND** szablon pozostaje dokumentem pomocniczym poza katalogami `openspec/specs/` i `openspec/changes/`

---

### Requirement: Osiem kroków procesu „Grill me”
Proces „Grill me” SHALL składać się z ośmiu kroków wykonywanych w podanej kolejności: analiza kodu i specyfikacji, wypisanie ryzyk, pytania pojedynczo z opcjami i rekomendacją, zapis decyzji, rozstrzygnięcie otwartych pytań, zdjęcie `#TO_REVIEW` po spełnieniu DoD, uruchomienie `make test_openspec` i potwierdzenie DoD.
#### Scenario: Wykonanie pełnego procesu
- **WHEN** prowadzona jest sesja „Grill me” dla zmiany OpenSpec
- **THEN** wszystkie osiem kroków są wykonane w podanej kolejności
- **AND** każdy krok pozostawia ślad w plikach zmiany lub w podsumowaniu sesji

#### Scenario: Pominięcie kroku analizy kodu
- **WHEN** agent próbuje zadać pytanie użytkownikowi bez wcześniejszego sprawdzenia kodu i specyfikacji
- **THEN** agent najpierw weryfikuje fakt w repozytorium
- **AND** pyta użytkownika tylko wtedy, gdy odpowiedź zależy od decyzji produktowej, priorytetu lub UX

#### Scenario: Walidacja przed uznaniem procesu za zakończony
- **WHEN** wszystkie decyzje zostały zapisane, a `#TO_REVIEW` zdjęty
- **THEN** uruchamiane jest `make test_openspec`
- **AND** proces nie jest uznawany za zakończony, dopóki walidacja nie przejdzie w trybie `--strict`

---

### Requirement: Pytania zadawane pojedynczo z opcjami i rekomendacją
Każde pytanie decyzyjne w sesji „Grill me” SHALL być zadawane pojedynczo i SHALL zawierać: krótki kontekst, dlaczego pytanie ma znaczenie, od 3 do 5 konkretnych opcji, wyraźnie oznaczoną rekomendację oraz skutki uboczne każdej opcji. Pytania SHALL być formułowane po polsku, chyba że użytkownik poprosi o inny język.

#### Scenario: Zadanie pytania decyzyjnego
- **WHEN** agent napotyka niejednoznaczność wymagającą decyzji użytkownika
- **THEN** zadaje jedno pytanie z kontekstem, 3–5 opcjami i rekomendacją
- **AND** wskazuje konsekwencje wyboru każdej opcji dla implementacji, testów lub kosztu

#### Scenario: Wiele niejednoznaczności w jednej zmianie
- **WHEN** sesja ujawnia kilka niejednoznaczności
- **THEN** agent zadaje je kolejno, jedno po drugim, dostosowując następne pytanie do odpowiedzi na poprzednie
- **AND** nie zalewa użytkownika listą wszystkich pytań naraz

#### Scenario: Wyraźna prośba o pytania w partii
- **WHEN** użytkownik wyraźnie poprosi o zadanie kilku pytań jednocześnie
- **THEN** agent może zadać pytania w partii
- **AND** każde pytanie zachowuje własny kontekst, opcje, rekomendację i skutki uboczne

---

### Requirement: Podział pytań na weryfikowalne przez AI i decyzyjne
Pytania w sesji „Grill me” SHALL być klasyfikowane na dwie grupy: pytania, na które agent AI odpowiada samodzielnie na podstawie kodu i specyfikacji, oraz pytania wymagające decyzji użytkownika. Agent SHALL NOT zadawać użytkownikowi pytań, na które odpowiedź wynika z repozytorium, a odpowiedzi AI SHALL być zapisane jako fakty lub decyzje z podaniem źródła (ścieżka pliku, nazwa specyfikacji, zachowanie w kodzie).

#### Scenario: Pytanie o fakt techniczny
- **WHEN** niejednoznaczność dotyczy struktury kolekcji Firestore, reguł bezpieczeństwa, istniejącego pola modelu lub komendy w `Makefile`
- **THEN** agent sprawdza odpowiedź w kodzie i specyfikacjach samodzielnie
- **AND** zapisuje ustalony fakt w notatkach bez zadawania pytania użytkownikowi

#### Scenario: Pytanie o decyzję produktową
- **WHEN** niejednoznaczność dotyczy priorytetu funkcji, zachowania UX, zakresu MVP lub akceptowalnego kosztu
- **THEN** agent przedstawia opcje i rekomendację użytkownikowi
- **AND** nie podejmuje wiążącej decyzji bez wyraźnego upoważnienia

#### Scenario: Upoważnienie do decyzji zastępczych
- **WHEN** użytkownik jawnie upoważni agenta do przyjęcia rekomendowanych opcji
- **THEN** agent zapisuje przyjęte decyzje wraz z informacją, że zostały podjęte na podstawie upoważnienia
- **AND** wyróżnia je jako decyzje zastępcze podlegające późniejszej weryfikacji

---

### Requirement: Zakres obszarów przepytywania zależny od rozmiaru zmiany
Sesja „Grill me” SHALL obejmować minimalny, stały zestaw obszarów: zachowanie produktu i przepływ użytkownika, model danych i Cloud Firestore, uprawnienia i bezpieczeństwo, przypadki brzegowe i stany błędów, działanie offline/PWA/mobile oraz tryb ciemny `dark:`, wydajność i koszt odczytów/zapisów, a także testy i kryteria akceptacji. Głębokość analizy każdego obszaru SHALL być proporcjonalna do rozmiaru i ryzyka zmiany, przy czym żaden obszar nie może zostać pominięty bez jawnego uzasadnienia.

#### Scenario: Duża zmiana funkcjonalna
- **WHEN** zmiana dodaje nowy moduł lub istotnie zmienia model danych
- **THEN** sesja obejmuje wszystkie obszary z pełną analizą scenariuszy, ryzyk i kosztów
- **AND** liczba i szczegółowość pytań odpowiadają skali zmiany

#### Scenario: Mała zmiana funkcjonalna
- **WHEN** zmiana modyfikuje pojedyncze zachowanie w istniejącym module
- **THEN** sesja może być skrócona, ale nadal jawnie potwierdza brak wpływu na pozostałe obszary
- **AND** pominięcie obszaru jest uzasadnione w `notes_and_questions.md`

#### Scenario: Wpływ na koszt Firestore
- **WHEN** zmiana dodaje odczyt, zapis lub nasłuch w Cloud Firestore
- **THEN** sesja zawiera pytanie lub analizę liczby operacji oraz wpływu na koszt i wydajność
- **AND** decyzja o akceptacji kosztu jest zapisana w `proposal.md`

---

### Requirement: Zapis decyzji i spójność dokumentów zmiany
Każda potwierdzona decyzja SHALL być zapisana w `proposal.md` w sekcji `## Decisions` jako ponumerowany, konkretny punkt, w `spec.md` jako testowalne wymaganie lub scenariusz, a w `notes_and_questions.md` w sekcji „Decyzje (potwierdzone)”. Dokumenty zmiany SHALL być wzajemnie spójne, a `spec.md` SHALL pozostawać jedynym źródłem prawdy dla wymagań.

#### Scenario: Zapis nowej decyzji
- **WHEN** użytkownik akceptuje jedną z opcji przedstawionych w sesji
- **THEN** decyzja jest dopisana do `## Decisions` w `proposal.md`
- **AND** jej skutek jest odzwierciedlony w wymaganiu lub scenariuszu w `spec.md` oraz w liście decyzji w `notes_and_questions.md`

#### Scenario: Sprzeczność między dokumentami
- **WHEN** `proposal.md`, `spec.md` lub `notes_and_questions.md` zawierają sprzeczne informacje
- **THEN** sprzeczność jest rozstrzygana na korzyść aktualnego `spec.md`
- **AND** pozostałe dokumenty są poprawiane tak, aby nie wprowadzały odmiennych wymagań

#### Scenario: Zmiana wcześniejszej decyzji
- **WHEN** w trakcie sesji zostaje zmieniona wcześniej podjęta decyzja
- **THEN** stara decyzja jest oznaczona jako zastąpiona wraz z datą lub numerem nowej decyzji
- **AND** wymagania i scenariusze w `spec.md` są zaktualizowane, a nie pozostawione w sprzeczności

---

### Requirement: Rozstrzyganie i jawne oznaczanie otwartych pytań
Sesja „Grill me” SHALL kończyć się rozstrzygnięciem wszystkich pytań albo jawnym oznaczeniem pytań otwartych w `notes_and_questions.md`. Każde otwarte pytanie SHALL mieć wskazanego właściciela decyzji, opis wpływu na implementację oraz informację, czy blokuje zdjęcie `#TO_REVIEW`. Pytanie blokujące SHALL uniemożliwiać uznanie specyfikacji za gotową.

#### Scenario: Pytanie nierozstrzygnięte przed implementacją
- **WHEN** pytanie pozostaje bez odpowiedzi po zakończeniu sesji
- **THEN** jest zapisane w sekcji „Pytania otwarte” z właścicielem, wpływem i statusem blokady
- **AND** nie jest pomijane milczeniem ani zamieniane na ukryte założenie w `spec.md`

#### Scenario: Pytanie blokujące
- **WHEN** otwarte pytanie dotyczy zachowania produktu, uprawnień lub modelu danych w sposób uniemożliwiający implementację
- **THEN** jest oznaczone jako blokujące
- **AND** znacznik `#TO_REVIEW` pozostaje w `spec.md` do czasu jego rozstrzygnięcia

#### Scenario: Pytanie nieblokujące
- **WHEN** otwarte pytanie dotyczy szczegółu, który można doprecyzować w trakcie implementacji bez zmiany wymagań
- **THEN** jest oznaczone jako nieblokujące
- **AND** `#TO_REVIEW` może zostać zdjęty po spełnieniu pozostałych warunków definition of done

---

### Requirement: Warunki zdjęcia znacznika przeglądu
Znacznik `#TO_REVIEW` SHALL być usuwany ze `spec.md` wyłącznie wtedy, gdy specyfikacja jest gotowa do implementacji: zawiera wymagania w formacie `### Requirement:` z co najmniej jednym scenariuszem `#### Scenario:` (**WHEN**/**THEN**/**AND**), nie jest sprzeczna z istniejącymi specyfikacjami, ma rozstrzygnięte lub jawnie oznaczone pytania, komplet decyzji w dokumentach zmiany oraz przechodzi `make test_openspec`.

#### Scenario: Spełnione definition of done
- **WHEN** wszystkie wymagania mają scenariusze, decyzje są zapisane, pytania blokujące rozstrzygnięte, a `make test_openspec` przechodzi
- **THEN** `#TO_REVIEW` jest usuwany z pierwszej linii `spec.md`
- **AND** specyfikacja jest uznawana za gotową do implementacji

#### Scenario: Niespełnione definition of done
- **WHEN** brakuje scenariusza, decyzji lub odpowiedzi na pytanie blokujące
- **THEN** `#TO_REVIEW` pozostaje w `spec.md`
- **AND** brakujące elementy są wskazane w podsumowaniu sesji

#### Scenario: Walidacja po zdjęciu znacznika
- **WHEN** `#TO_REVIEW` został zdjęty
- **THEN** `make test_openspec` jest uruchamiane ponownie po wszystkich zmianach
- **AND** ewentualne błędy walidacji są naprawiane przed zakończeniem zadania

---

### Requirement: Zakres zmiany ograniczony do procesu i dokumentacji
Wprowadzenie zasady „Grill me” SHALL dotyczyć wyłącznie procesu pracy i dokumentacji: `AGENTS.md`, `openspec/templates/grill-me.md` oraz plików zmian OpenSpec. Zmiana SHALL NOT modyfikować kodu aplikacji Elm, reguł `firestore.rules`, konfiguracji Firebase/Vite ani istniejących testów aplikacji.

#### Scenario: Implementacja zmiany
- **WHEN** zmiana jest wdrażana
- **THEN** modyfikowane są wyłącznie pliki procesu i dokumentacji wymienione w specyfikacji
- **AND** `make elm_test` oraz `make e2e_test` nie wymagają zmian z powodu tej zmiany

#### Scenario: Weryfikacja zakresu
- **WHEN** autor zmiany sprawdza diff przed zakończeniem
- **THEN** diff nie zawiera zmian w kodzie aplikacji ani w regułach bezpieczeństwa
- **AND** zawiera regułę w `AGENTS.md`, szablon `openspec/templates/grill-me.md` oraz aktualizację plików zmiany

---

### Requirement: Spójność z istniejącymi regułami repozytorium
Reguła „Grill me” SHALL być spójna z pozostałymi regułami `AGENTS.md`, w szczególności z wymogiem uruchamiania testów wyłącznie przez `make` oraz z obowiązkiem dopisania wpisu do `CHANGELOG.md` po zakończeniu zadania. Reguła SHALL NOT duplikować tych wymagań ani ich osłabiać.

#### Scenario: Zakończenie zadania dokumentacyjnego
- **WHEN** zadanie wprowadzające lub stosujące zasadę „Grill me” jest zakończone
- **THEN** wpis w `CHANGELOG.md` jest dodawany zgodnie z regułą repozytorium
- **AND** testy są uruchamiane wyłącznie przez `make`, bez bezpośredniego wywoływania `openspec validate`

#### Scenario: Konflikt z istniejącą regułą
- **WHEN** nowa reguła „Grill me” wydaje się sprzeczna z istniejącą regułą `AGENTS.md`
- **THEN** pierwszeństwo ma istniejąca reguła repozytorium
- **AND** sprzeczność jest rozstrzygana przez doprecyzowanie treści, a nie przez obejście reguły
