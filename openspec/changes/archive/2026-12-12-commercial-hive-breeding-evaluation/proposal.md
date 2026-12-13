# Proposal: Ocena hodowlana uli towarowych

## Why
Pszczelarz prowadzący pasiekę towarową potrzebuje powtarzalnego, ustrukturyzowanego przeglądu hodowlanego każdej rodziny, aby porównywać czerwienie, nastrój rojowy, łagodność, miodność i zdrowotność w czasie. Obecnie szczegóły ula oferują wyłącznie swobodne notatki, więc ocena jest niejednolita, trudna do porównania i nie daje się wygodnie wyeksportować. Funkcja ma być opcjonalna i domyślnie wyłączona, aby nie komplikować widoku użytkownikom, którzy nie prowadzą oceny hodowlanej.

## What Changes
- Nowe ustawienie użytkownika `enableBreedingEvaluation` (boolean), domyślnie `false`, z przełącznikiem **„Włącz ule w ocenie hodowlanej”** w Ustawieniach, w sekcji **Pasieczyska towarowe**, bezpośrednio pod przełącznikiem **„Włącz Pasieczyska Towarowe”**.
- Nowa flaga ula towarowego `breedingEvaluationEnabled` (boolean), domyślnie `false`, z checkboxem **„Ul w ocenie”** w zwijanej sekcji **„Ustawienia”** szczegółów ula. Checkbox jest widoczny tylko po włączeniu ustawienia globalnego.
- Po zaznaczeniu **„Ul w ocenie”** pod sekcją **„Ustawienia”** pojawia się drugi zwijany komponent **„Przegląd do oceny”** z formularzem 23 pytań w 5 sekcjach oraz metadanymi: data przeglądu, ocena ogólna, rekomendacja i dodatkowe uwagi.
- Zapis przeglądu tworzy **wyłącznie normalną notatkę** w istniejącej podkolekcji `hives/{hiveId}/notes`. Nie powstaje nowa kolekcja ani dokument oceny. Notatka zawiera czytelny raport i stały format kluczy umożliwiający późniejszy eksport.
- Przycisk **„Eksportuj dane z oceny”** w sekcji oceny bieżącego ula otwiera okno zakresu dat i generuje CSV z przeglądami tego ula.
- Przycisk **„Eksportuj dane z oceny”** w Ustawieniach, w sekcji Pasieczyska towarowe, generuje CSV ze wszystkich uli towarowych użytkownika, które mają aktualnie zaznaczone **„Ul w ocenie”**.
- Eksport filtruje po dacie przeglądu wpisanej w formularzu, a gdy jej nie da się odczytać — po dacie zapisu notatki. Zakres dat jest włącznie.
- Zachowanie spójności z architekturą BeeLog (Elm MVU, Cloud Firestore, i18n PL/EN, tryb ciemny, dostępność, testy `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`).

## Decisions
1. **Opt-in globalny:** `enableBreedingEvaluation` jest domyślnie `false` dla nowego użytkownika i dla istniejącego użytkownika, którego ustawienia nie zawierają tego pola. Wartość jest przechowywana w `users/{uid}` i przywracana po zalogowaniu.
2. **Zależność od modułu towarowego:** przełącznik oceny jest widoczny w sekcji Pasieczyska towarowe. Gdy moduł towarowy jest wyłączony, przełącznik oceny jest nieaktywny z wyjaśnieniem, a jego zapisana wartość pozostaje bez zmian.
3. **Opt-in per ul:** `breedingEvaluationEnabled` jest polem dokumentu ula towarowego, domyślnie `false`. Checkbox „Ul w ocenie” pojawia się w sekcji „Ustawienia” tylko przy włączonym ustawieniu globalnym i zapisuje się natychmiast po zmianie.
4. **Tylko notatka:** zapis przeglądu nie tworzy dokumentu w nowej podkolekcji ocen. Wynik jest normalną notatką ula, widoczną w istniejącej sekcji „Notatki”, z automatycznym autorem i znacznikiem czasu. Historia przeglądów to lista notatek. Konsekwencja: formularz nie wczytuje poprzedniego przeglądu do edycji; notatkę można edytować lub usunąć istniejącymi mechanizmami notatek, a każde zapisanie formularza tworzy nową notatkę.
5. **Zakres formularza:** 23 pytania z 5 sekcji podanych przez użytkownika oraz metadane: data przeglądu (wymagana, domyślnie dzisiaj, bez dat przyszłych), ocena ogólna 1–5 (opcjonalna), rekomendacja „Zostawić matkę / Obserwować / Wymienić matkę” (opcjonalna) i dodatkowe uwagi (opcjonalne). Nie dodajemy innych pytań merytorycznych w tej zmianie.
6. **Kompletność:** wszystkie odpowiedzi poza datą są opcjonalne. Notatka zawsze zawiera wszystkie 23 pytania; brak odpowiedzi jest zapisywany jako „—”. Pozwala to zachować porównywalny raport także przy szybkim przeglądzie.
7. **Format notatki jako kontrakt eksportu:** notatka zaczyna się od znacznika `[BeeLog ocena hodowlana v1]`, a dane są zapisane w stabilnych wierszach `[KLUCZ] etykieta: wartość`. Klucze pytań to `[Q1]`–`[Q23]`, z podkluczami `[Q9a]`, `[Q9b]`, `[Q16a]`, `[Q16b]`, `[Q17]`, `[Q17T]`, `[Q19a]`, `[Q19b]`, `[Q21a]`, `[Q21b]`, `[Q20I]`. Metadane używają `[DATA]`, `[OCENA]`, `[REKOMENDACJA]` i `[UWAGI]` (uwagi jako ostatni klucz, mogą być wieloliniowe). Etykiety są tłumaczone PL/EN, ale klucze pozostają stałe.
8. **Zapis jawny:** formularz nie zapisuje odpowiedzi automatycznie. Przycisk „Zapisz przegląd” tworzy jedną notatkę, czyści odpowiedzi (data wraca do dzisiejszej), pozostawia sekcję otwartą i pokazuje potwierdzenie. Błąd zapisu zachowuje wpisane dane i pokazuje komunikat. Zwijanie i rozwijanie sekcji nie czyści szkicu; szkic nie jest zapisywany w Firestore ani `localStorage`.
9. **Eksport bieżącego ula:** przycisk w sekcji „Przegląd do oceny” otwiera okno „Eksportuj dane z oceny” z polami „Od” i „Do”. Eksport obejmuje wyłącznie bieżący ul, przeglądy z zakresu włącznie i generuje CSV przez istniejący mechanizm `jsDownloadCsv`.
10. **Eksport z Ustawień:** przycisk w sekcji Pasieczyska towarowe, pod przełącznikiem oceny, obejmuje wszystkie ule towarowe użytkownika ze wszystkich pasieczysk, ale **tylko te, które mają aktualnie zaznaczone „Ul w ocenie”**. Ule z wyłączoną flagą są pomijane, nawet jeśli mają starsze notatki z oceną. Przycisk jest nieaktywny, gdy ustawienie globalne jest wyłączone.
11. **Filtr daty:** zakres od–do filtruje po dacie przeglądu `[DATA]`. Jeśli notatka nie ma czytelnej daty przeglądu, używana jest data zapisu notatki. Zakres jest włącznie, a data „Do” nie może być wcześniejsza niż „Od”.
12. **Format CSV:** szeroki, jedna notatka z oceną = jeden wiersz. Kolumny obejmują datę przeglądu, datę zapisu, identyfikatory i nazwy pasieczyska oraz ula, identyfikator notatki, autora, wszystkie pytania (z rozbiciem podkluczy), ocenę ogólną, rekomendację i uwagi. CSV używa UTF-8 z BOM, separatora `;`, końców linii CRLF i escapowania pól zgodnego z istniejącym eksportem hodowli matek.
13. **Brak nowych kolekcji i reguł:** dane pozostają w istniejących dokumentach `users/{uid}`, `hives/{hiveId}` i `hives/{hiveId}/notes`. Wystarczają istniejące reguły Firestore; funkcja nie dodaje publicznego dostępu, Cloud Functions ani indeksów złożonych. Globalny eksport odpytuje istniejące, autoryzowane dane na żądanie użytkownika.
14. **Cykl życia i zachowanie danych:** wyłączenie ustawienia globalnego lub flagi ula ukrywa checkbox/sekcję, ale nie usuwa flag ani notatek. Ponowne włączenie przywraca widoczność. Notatki pozostają normalnymi notatkami i można je przeglądać oraz edytować bez funkcji oceny.
15. **Zakres poza funkcją:** brak oceny ulików weselnych, brak automatycznego scoringu, rankingu rodzin, wykresów i rekomendacji algorytmicznych; brak eksportu z widoku listy uli lub pasieczyska poza Ustawieniami; brak zmian w publicznych profilach i katalogu pasiek.

## Capabilities

### New Capabilities
- `commercial-hive-breeding-evaluation`: opt-in breeding evaluation form for commercial hives, note-based storage, and per-hive/global CSV exports.

### Modified Capabilities
- `collapsible-hive-settings`: dopuszczenie drugiej zwijanej sekcji „Przegląd do oceny” w szczegółach ula towarowego, niezależnej od sekcji „Ustawienia”.

## Impact
- Affected specs: `commercial-hive-breeding-evaluation` (nowa) oraz `collapsible-hive-settings` (zmodyfikowane wymaganie o zwijanych sekcjach).
- Affected code: `frontend/src/Types/Core.elm` (flagi i stan formularza), `frontend/src/Types/Decoders.elm` (domyślne wartości), `frontend/src/Main.elm` (komunikaty, walidacja, zapis notatki, eksport), `frontend/src/Views/Settings.elm` (przełącznik i eksport globalny), `frontend/src/Views/HiveDetail.elm` (checkbox i sekcja oceny), `frontend/src/I18n.elm` (PL/EN), `frontend/src/QueenRearing/Csv.elm` lub nowy moduł CSV (parser i generator), `frontend/src/index.js` (porty pobierania notatek i eksportu, stan E2E), testy `frontend/tests/` i `e2e/`.
- Bez zmian: `firestore.rules`, `firestore.indexes.json`, Cloud Functions, publiczne widoki.
- Wymagane testy: `make elm_test`, `make e2e_test`, `make rules_test`, `make test_openspec`. Testy reguł potwierdzają, że nowe pola i notatki nie rozszerzają dostępu poza istniejące uprawnienia.
