# Notatki i pytania — tagowanie notatek uli

## Decyzje (potwierdzone)

1. **Zakres:** tagowanie dotyczy wszystkich uli korzystających z istniejącej sekcji „Notatki”, nie tylko uli towarowych. Nazwa zmiany pozostaje `commercial-hive-note-tagging`.
2. **Stała lista + tagi własne:** standardowe tagi to `warroza`, `karmienie`, `matka`, `przeglad`, `leczenie`, `inne`; użytkownik może dodać własny tag.
3. **Wiele tagów, filtr jednego:** notatka może mieć do 5 tagów, a lista notatek filtruje się po dokładnie jednym tagu albo po wyczyszczeniu filtra.
4. **Dane:** tagi są listą stringów w istniejącym dokumencie notatki (`hives/{hiveId}/notes`). Brak nowej kolekcji, indeksu, reguły ani Cloud Function.
5. **Kompatybilność:** brak pola `tags` oznacza pustą listę. Notatki z innych funkcji pozostają bez tagów do czasu ręcznej edycji.
6. **Normalizacja:** tagi własne są przycinane, porównywane bez wielkości liter i ograniczone do 24 znaków. Wpis pasujący do standardowego klucza lub etykiety PL/EN jest zamieniany na tag standardowy.
7. **Filtrowanie:** filtr działa po stronie klienta na wczytanych notatkach; „Pokaż więcej” doładowuje kolejne i ponownie stosuje filtr. Filtr resetuje się przy zmianie karty ula.
8. **Poza zakresem:** globalne zarządzanie tagami, kolory tagów, automatyczne tagowanie, statystyki, wyszukiwanie między ulami i migracja treści.

## Rozstrzygnięte pytania (Grill me)

1. **Czym mają być tagi?** Użytkownik wybrał „Stała lista + własne”. Standardowe tagi mają stabilne klucze i tłumaczenia, a własne są dowolnym tekstem użytkownika.
2. **Ile tagów i jak filtrować?** Użytkownik wybrał „Wiele tagów, filtr jednego”. Limit to 5 tagów na notatkę; filtr jest pojedynczy.
3. **Czy tylko ule towarowe?** Użytkownik wybrał „Wszystkie ule”. Funkcja korzysta z istniejącego widoku notatek i nie różnicuje typu pasieki.
4. **Czy tagi mają być osobną kolekcją?** Nie. Użytkownik wcześniej wybrał notatki jako źródło danych dla funkcji uli; tagi są częścią istniejącej notatki, więc nie tworzymy nowej kolekcji ani indeksu.
5. **Czy filtr ma działać serwerowo?** Nie w tym zakresie. Filtr po stronie klienta nie wymaga indeksu i wystarcza dla wczytanej strony notatek; „Pokaż więcej” uzupełnia dane.

## Fakty ustalone z kodu (AI-resolvable)

- `Note` w `frontend/src/Types/Core.elm` ma pola `id`, `text`, `authorId`, `authorEmail`, `timestamp`, `timestampEpoch`, `timestampDate`; nowe pole `tags` można dodać bez zmiany ścieżki dokumentu.
- `decodeNotes` w `frontend/src/Types/Decoders.elm` używa `Decode.map7 Note`; dodanie pola wymaga przejścia na `Decode.map8` i domyślnej pustej listy dla braku `tags`.
- Sekcja „Notatki” i karta notatki są w `frontend/src/Views/HiveDetail.elm` (`hiveDetailView`, `noteItemView`). Ten widok jest używany przez listę uli towarowych i Todo, więc zmiana obejmuje wszystkie ule z tą kartą.
- Nowa notatka jest zapisywana przez `jsSaveNote`, edycja przez `jsUpdateNote`, a usuwanie przez `jsDeleteNote` w `frontend/src/index.js`; `subscribeNotes` buduje obiekty notatek i wysyła je przez `notesReceived`.
- Porty notatek nie mają obecnie pola `tags`; trzeba rozszerzyć payload po stronie Elma i JS oraz stan E2E w `localStorage`.
- `jsLoadMoreNotes` i `notesHasMore` obsługują paginację; filtr klienta musi być stosowany po każdym doładowaniu.
- Reguły Firestore obejmują istniejącą podkolekcję notatek regułą właściciela; tagi nie wymagają nowych reguł.
- W projekcie nie ma globalnego modułu tagów ani komponentu chipów; nowy czysty moduł `Notes/Tags.elm` i istniejące klasy UI wystarczą.
- i18n jest w `frontend/src/I18n.elm`; standardowe tagi wymagają etykiet PL/EN, a tagi własne nie są tłumaczone.

## Otwarte pytania

Brak pytań blokujących implementację. Poniższe kwestie są świadomie odłożone:

1. **Czy tagi własne mają być współdzielone między notatkami i ulami?** Obecnie każdy tag własny jest tekstem w notatce; brak globalnego słownika. Właściciel: produkt. Wpływ: ewentualne autouzupełnianie i deduplikacja między notatkami. Nie blokuje.
2. **Czy dodać kolory tagów?** Poza zakresem; wymaga decyzji projektowej i spójności z motywem. Właściciel: produkt. Wpływ: dodatkowe mapowanie kolorów i testy kontrastu. Nie blokuje.
3. **Czy filtrować serwerowo po tagu?** Obecnie filtr klienta obejmuje wczytane notatki. Wersja serwerowa wymaga `array-contains`, osobnego strumienia i obsługi paginacji. Właściciel: produkt. Wpływ: koszt odczytów i złożoność. Nie blokuje.
4. **Czy tagować automatycznie notatki pomiarowe i oceny hodowlane?** Poza zakresem; można dodać później przez znaczniki tych funkcji. Właściciel: produkt. Wpływ: mapowanie markerów na tagi. Nie blokuje.

## Pominięte obszary checklisty i uzasadnienie

- **Offline/PWA:** tagi korzystają z istniejącego zapisu notatek i nie dodają własnego cache ani listenerów. Brak dodatkowych wymagań.
- **Wydajność i koszt odczytów:** brak nowych zapytań i indeksów; filtr działa na już wczytanej liście, a „Pokaż więcej” korzysta z istniejącej paginacji.
- **Uprawnienia i bezpieczeństwo:** brak nowej kolekcji i publicznego dostępu; obowiązują istniejące reguły właściciela pasieki. Testy reguł potwierdzają brak rozszerzenia.
- **Przypadki brzegowe:** ujęto brak tagów, stare notatki, duplikaty, limit 5, za długi tag, pusty tag, anulowanie edycji, brak wyników filtra i doładowanie z filtrem.
- **Tryb ciemny i mobile:** ujęte w specyfikacji `ui-ux-hive-detail` i testach E2E; chipy zawijają się, a cele dotykowe mają 44 px.
- **Testy i kryteria akceptacji:** ujęte w `tasks.md` i scenariuszach `spec.md`.

## Uwagi implementacyjne

- **Kolejność tagów:** standardowe w stałej kolejności, własne po nich; duplikaty usuwane przed zapisem.
- **Normalizacja:** trim + lowercase tylko do porównań; zapis zachowuje tekst własny bez prefiksu.
- **Mapowanie standardów:** `warroza`/`Warroza`/`Varroa` → `warroza`; analogicznie dla pozostałych etykiet.
- **Limit:** maksymalnie 5 tagów; przy piątym tagu przycisk dodawania jest nieaktywny, a próba dodania szóstego pokazuje komunikat.
- **E2E:** nowe tagi muszą być zapisane w `state.notes[hiveId]`, inaczej testy nie zobaczą ich po ponownym wczytaniu.
- **Reset filtra:** przy wejściu do innej karty ula ustawić `noteTagFilter = Nothing`; nie zapisywać filtra w `localStorage`.
- **Bez migracji:** stare notatki dekodują się z pustą listą tagów.

## Definition of done (Grill me)

- Każde wymaganie ma co najmniej jeden scenariusz `#### Scenario:` z WHEN/THEN — tak.
- Brak sprzeczności z istniejącymi specyfikacjami; nowe wymaganie dla `ui-ux-hive-detail` jest dodane, a `hive-note-tagging` jest nową capability — tak.
- Wszystkie pytania rozstrzygnięte lub jawnie odłożone z właścicielem, wpływem i statusem blokady — tak.
- Każdy pominięty obszar checklisty ma uzasadnienie — tak.
- `openspec validate commercial-hive-note-tagging --type change --strict` przechodzi — tak. Pełne `make test_openspec` przechodzi: 64/64.
- `#TO_REVIEW` nie jest dodawany; specyfikacja jest gotowa po zielonej walidacji.

## Korekta 2026-12-11 — decyzje użytkownika (zastępują wcześniejsze)

Użytkownik zmienił zakres po pierwszej implementacji; poniższe decyzje zastępują sprzeczne fragmenty powyżej (w tym „Tagi własne (opcjonalnie)”, tag „Inne” i edytory formularzowe). Historia pozostaje powyżej.

- **Brak tagów własnych**, brak pola tekstowego tagu, brak tagu „Inne” — tylko pięć tagów standardowych.
- **Kolory:** Warroza czerwony, Karmienie ciemnozielony, Matka jasnoniebieski, Przegląd żółty, Leczenie niebieski.
- **Dodawanie tylko do istniejącej notatki:** przycisk `#` na karcie notatki otwiera picker z tagami możliwymi do dodania; kliknięcie tagu dodaje go od razu; przycisk `X` zamyka picker (ponowne kliknięcie `#` też). Picker pozostaje otwarty po dodaniu kolejnego tagu.
- **Kliknięcie chipa tagu na notatce usuwa tag** (zapis przez `jsUpdateNote`). Filtrowanie listy pozostaje na pasku filtrów.
- **Tagi mniejsze i zgrabniejsze:** chipy (i opcje pickera) mają małe paddingi wokół napisów, bez zbędnych marginesów/spacji; zastępuje to wcześniejsze wymaganie celów ≥ 44 px dla chipów tagów (decyzja użytkownika, 2026-12-11). Przyciski głównego formularza zachowują dotychczasowe rozmiary.
- Przy tworzeniu notatki i w edycji tekstu nie ma kontrolek tagów; nowa notatka powstaje bez tagów.

### Grill me — korekta (obszary)

- **Zachowanie produktu / przepływ:** decyzje powyżej rozstrzygają przepływ `#` → picker → klik dodaje, `X` zamyka, klik chipa usuwa. Brak otwartych pytań.
- **Model danych / Firestore:** bez zmian względem poprzedniej wersji — lista `tags` w istniejącym dokumencie, bez migracji; `addTag` przyjmuje tylko standardowe.
- **Uprawnienia i bezpieczeństwo:** bez zmian (istniejące reguły właściciela; brak nowej kolekcji).
- **Przypaki brzegowe:** wszystkie pięć tagów obecnych → picker bez opcji („Wszystkie tagi dodane”); tagi legacy (własne/`inne`/`Ramka pracy`) wyświetlane neutralnie i usuwalne kliknięciem; otwarcie pickera na innej notatce zamyka poprzedni; limit 5 wynika z liczby tagów standardowych.
- **Offline/PWA:** dodanie/usunięcie tagu to zapis `jsUpdateNote` jak edycja tekstu; brak nowego cache/listenerów.
- **Mobile / tryb ciemny:** kolory stałe z czytelnym tekstem w obu motywach; cele 44 px dla `#`, `X`, opcji i chipów; zawijanie przy 375 px.
- **Wydajność:** bez nowych zapytań; filtr w pamięci jak wcześniej.
- **Testy:** zaktualizowane scenariusze Elm/E2E (picker, kolory, usuwanie kliknięciem, brak edytora formularza, brak własnych/`Inne`).

Definition of done korekty: wymagania testowalne ze scenariuszami, brak sprzeczności proposal/design/spec/notes, brak otwartych pytań blokujących, `make test_openspec` zielone.
