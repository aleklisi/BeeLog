# Tasks

## 1. Model i dekodowanie

- [ ] 1.1 Dodać `tags : List String` do `Note` w `frontend/src/Types/Core.elm` oraz zaktualizować `decodeNotes` w `frontend/src/Types/Decoders.elm`, aby brak pola oznaczał pustą listę. Zweryfikować testem jednostkowym dekodowanie notatki bez `tags` i z listą tagów.
- [ ] 1.2 Dodać pola stanu formularza i filtra do `Model` (`newNoteTags`, `customTagInput`, `noteTagError`, `editingNoteTags`, `noteTagFilter`) oraz ich wartości początkowe. Zweryfikować `make elm_test`, że model kompiluje się bez zmian w istniejących przepływach.

## 2. Logika tagów

- [ ] 2.1 Utworzyć czysty moduł `frontend/src/Notes/Tags.elm` ze stałą listą tagów, normalizacją, mapowaniem etykiet PL/EN na klucze, dodawaniem i usuwaniem tagów, limitem 5 tagów oraz filtrowaniem notatek. Zweryfikować testami jednostkowymi normalizację, duplikaty, za długi tag, pusty tag, mapowanie `Warroza`/`Varroa` i limit.
- [ ] 2.2 Podłączyć moduł tagów do `update` w `frontend/src/Main.elm`: obsłużyć zaznaczenie tagu standardowego, dodanie i usunięcie tagu własnego, zmianę pola oraz wybór i czyszczenie filtra. Zweryfikować `make elm_test` dla reducera i braku zmian tagów przy anulowaniu edycji.

## 3. Zapis i odczyt

- [ ] 3.1 Rozszerzyć port `jsSaveNote` i jego obsługę w `frontend/src/index.js` o `tags`; zapisywać tablicę tagów w istniejącym dokumencie notatki oraz w stanie E2E. Zweryfikować testem E2E, że nowa notatka z tagami pojawia się po ponownym wczytaniu.
- [ ] 3.2 Rozszerzyć port `jsUpdateNote` i obsługę w `frontend/src/index.js` o `tags`; aktualizować tekst i tagi razem oraz w stanie E2E. Zweryfikować testem E2E edycję, usunięcie wszystkich tagów i anulowanie edycji.
- [ ] 3.3 Rozszerzyć `subscribeNotes` w `frontend/src/index.js` o odczyt `data.tags` z domyślną pustą listą i przekazywanie tagów w `notesReceived`. Zweryfikować testem E2E, że stare notatki bez tagów są widoczne i edytowalne.

## 4. Edytor tagów

- [ ] 4.1 Dodać do sekcji „Notatki” w `frontend/src/Views/HiveDetail.elm` edytor tagów nowej notatki: sześć standardowych tagów jako przełączane chipy, pole własnego tagu, przycisk dodania, listę wybranych chipów z usuwaniem, licznik `N/5` i komunikaty błędów. Zweryfikować testem E2E dodanie tagów standardowych i własnego oraz widoczność licznika.
- [ ] 4.2 Dodać ten sam edytor do trybu edycji notatki, wczytywać tagi w `StartEditNote`, zapisywać je w `SubmitUpdateNote` i czyścić przy anulowaniu. Zweryfikować testem E2E edycję tagów istniejącej notatki i brak zmian po anulowaniu.
- [ ] 4.3 Czyścić tekst, wybrane tagi, pole własnego tagu i błąd po udanym zapisie; przy błędzie zapisu zachować wartości i pokazać komunikat. Zweryfikować testem E2E obie ścieżki.

## 5. Chipy i filtr

- [ ] 5.1 Wyświetlić tagi notatki jako chipy na karcie notatki w `frontend/src/Views/HiveDetail.elm`; kliknięcie chipu ma ustawiać filtr, a chipy nie mogą ukrywać tekstu. Zweryfikować testem E2E widoczność chipów i ustawienie filtra kliknięciem.
- [ ] 5.2 Dodać pasek filtrów nad listą notatek z pozycją „Wszystkie” i tagami występującymi w wczytanych notatkach; filtrować po jednym tagu i czyścić filtr ponownym kliknięciem albo „Wszystkie”. Zweryfikować testem E2E filtrowanie, czyszczenie i reset przy zmianie ula.
- [ ] 5.3 Obsłużyć stan pusty filtra oraz „Pokaż więcej” z aktywnym filtrem; po doładowaniu ponownie zastosować filtr. Zweryfikować testem E2E brak wyników i doładowanie starszych notatek.

## 6. i18n, dostępność i wygląd

- [ ] 6.1 Dodać do `frontend/src/I18n.elm` etykiety standardowych tagów oraz wszystkie komunikaty i stany filtra w PL/EN. Zweryfikować testem E2E przełączenie języka i brak nieprzetłumaczonych literałów standardowych tagów.
- [ ] 6.2 Dodać `aria-pressed`, widoczny fokus, etykiety przycisków usunięcia i czytelny stan aktywny filtrów; zapewnić zawijanie chipów i cele dotykowe 44 px na telefonie. Zweryfikować testem E2E nawigację klawiaturą, widok 375 px i tryb ciemny.

## 7. Weryfikacja i dokumentacja

- [ ] 7.1 Uruchomić `make elm_test`, `make e2e_test`, `make rules_test` i `make test_openspec`; naprawić błędy i potwierdzić zielony wynik.
- [ ] 7.2 Sprawdzić scenariusz end-to-end: notatka bez tagów, notatka z tagami standardowymi i własnym, edycja, usunięcie tagów, filtr, stan pusty, „Pokaż więcej”, zmiana ula i stare notatki.
- [ ] 7.3 Dopisać wpis do `CHANGELOG.md` i sprawdzić `README.md`; zaktualizować README tylko jeśli tagowanie zmienia widoczną funkcję lub strukturę opisaną w README.
