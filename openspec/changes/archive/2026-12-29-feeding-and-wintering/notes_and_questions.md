# Grill me — notatki i pytania (`feeding-and-wintering`)

## Fakty AI-resolvable (zweryfikowane w repozytorium)

- Tag `karmienie` istnieje już w `openspec/specs/hive-note-tagging/spec.md`.
- Wzorzec zapisu strukturyzowanego w treści zwykłej notatki (`[BeeLog akcja ula]`, `[BeeLog leczenie v1]`) jest już używany przez `commercial-apiary-harvest-statistics` i `zwalczanie-warrozy-ule-towarowe`.
- Pole `isActive : Bool` istnieje w modelu `Hive` (`openspec/specs/aktywnosc-ula/spec.md`).

## Ocena obszarów checklisty Grill me

- **Zachowanie produktu i przepływ użytkownika:** zakładka ula i podwidok pasieki są kontrolowane opcjonalnym przełącznikiem modułu w ustawieniach pasiek towarowych; decyzja zapisana poniżej. CSV eksportuje aktualnie wyfiltrowane podsumowanie.
- **Model danych oraz Cloud Firestore:** brak nowych kolekcji i zmian w `firestore.rules`.
- **Uprawnienia i bezpieczeństwo:** dziedziczy uprawnienia istniejących notatek (w tym `owner`/`editor`/`viewer` ze współdzielenia pasiek).
- **Przypadki brzegowe i stany błędów:** rozdzielenie `l` vs `kg`, ignorowanie luźnych notatek z tagiem `Karmienie`, brak dzielenia przez 0 przy braku ocen zimowli.
- **Offline, PWA, mobile, `dark:`:** w pełni kompatybilne z `offline-pwa-mode` (zwykłe zapisy notatek) oraz `Ui.Components` / `dark:`.
- **Wydajność i koszt:** zero nowych odczytów na karcie ula; leniwe ładowanie notatek na widoku pasieki.
- **Testy i kryteria akceptacji:** `FeedingRecordTest.elm` + E2E.

## Decyzje (potwierdzone)

1. **Widoczność modułu:** właściciel wybrał przełącznik w ustawieniach pasiek towarowych; moduł jest domyślnie wyłączony i po włączeniu pokazuje zakładkę ula oraz podwidok pasieki. Wpływ: dodatkowa flaga ustawień użytkownika, brak migracji notatek. Potwierdzenie: odpowiedź właściciela „B” w sesji implementacji.
2. **Format zapisu i jednostki:** używamy istniejących notatek ula i oddzielnych sum `l` oraz `kg`, bez automatycznej konwersji. Źródło: propozycja i projekt tej zmiany; brak nowych kolekcji i uprawnień.

## Otwarte pytania (nieblokujące)

1. **Przeliczanie na kg cukru:** czy w przyszłości dodać opcjonalny przelicznik suchej masy cukru z syropu 3:2 / 1:1 / inwertu? Właściciel: właściciel repo. Wpływ: wyłącznie przyszły zakres; v1 przechowuje i sumuje surowe `kg` oraz `l`, więc nie blokuje wdrożenia.

## Definition of done

- Wymagania mają scenariusze WHEN/THEN/AND, bez otwartych pytań blokujących.
- Przepływ, model danych, uprawnienia, błędy i jednostki, offline/mobile/dark mode, koszt odczytów oraz testy oceniono powyżej; szczegóły opisują `design.md`, testy Elm i E2E.
- Wcześniejszy `make all_test` przechodził (Elm 681/681, E2E 274/274, OpenSpec 89/89, JS 30/30); po dodaniu scenariusza przełącznika i uruchomieniu równoległej zmiany ten wynik nie jest już aktualny.
- Pierwszy późniejszy przebieg E2E wykazał brak przekazania ustawień do fixture; przekazanie poprawiono, ale nie udało się ponownie zweryfikować E2E z powodu błędów kompilacji opisanej zmiany równoległej.
- Aktualne `make test_openspec` przechodzi 89/89. Aktualne `make elm_test` oraz późniejszy przebieg `make e2e_test` blokują błędy równoległej zmiany `akcje-grupowe-pasieki` (brak `Views.GroupActions`, `CHSubViewGroupActions` bez obsługi w `Update.Varroa`/`Views.PasieczyskoTowarowe`, błędy typów w `Update.GroupActions`).
- **Pozostało:** po naprawieniu równoległych błędów kompilacji uruchomić ponownie `make all_test`, potwierdzić nowe scenariusze E2E i zakończyć zadanie 4.3. Do tego czasu `#TO_REVIEW` pozostaje na specyfikacji.
