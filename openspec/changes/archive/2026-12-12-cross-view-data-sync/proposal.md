# Proposal: Spójność danych między widokami bez odświeżania strony

## Why
Po zmianie danych w jednym widoku BeeLog potrafi pokazać nieaktualny stan po powrocie do widoku nadrzędnego lub pochodnego — np. zmiana stanu ulika weselnego, a następnie powrót do jego trutowiska, może wymagać ręcznego odświeżenia strony, zanim karta pasieczyska pokaże nowy stan i nowe liczniki. Takie rozjazdy między widokami obniżają zaufanie do danych i utrudniają pracę w pasiece.

## What Changes
- Ustanowienie jednego źródła prawdy w pamięci aplikacji dla danych pasiek: pasieczysk, uli towarowych, ulików weselnych i notatek, wraz z natychmiastowym propagowaniem każdej zaakceptowanej zmiany do wszystkich widoków, które z tych danych korzystają.
- Objęcie gwarancją widoków pochodnych: kart pasieczysk (liczniki i alerty wymagające uwagi), list uli/ulików, kart szczegółów, listy To-Do oraz metryk widoku Performance.
- Objęcie wszystkich mutacji danych pasiek: tworzenia, edycji, usuwania, zmiany kolejności, przenoszenia ulików, zmiany stanu ulika, zapisu/edycji/usunięcia notatek oraz automatycznych przejść stanów.
- Aktualizacja optymistyczna z wycofaniem błędu: zmiana jest widoczna natychmiast, a nieudany zapis przywraca ostatni potwierdzony stan lub wymusza ponowną synchronizację i pokazuje błąd.
- Reakcja na zmiany z Firestore w otwartym widoku przez istniejący rejestr listenerów; widok nieotwarty pobiera świeże dane przy wejściu i nie renderuje nieaktualnego cache jako aktualnego.
- Zachowanie bez przeładowania strony i bez ręcznego odświeżania; nawigacja korzysta z bieżącego modelu i danych już załadowanych.
- Parytet trybu testowego E2E: zapis w `window.__E2E__` aktualizuje wszystkie powiązane wycinki stanu, nie tylko aktualnie wyświetlaną listę.
- Dodanie testów jednostkowych Elm dla propagacji zmian i przejść nawigacyjnych oraz testów E2E dla powrotu z karty szczegółów do listy/pasieczyska bez przeładowania.
- Poza zakresem pozostają moduły hodowli matek, ustawień użytkownika i profili publicznych oraz zmiany schematu Firestore i reguł bezpieczeństwa.

## Decisions
1. **Zakres danych:** gwarancja obejmuje pasieczyska, ule towarowe, uliki weselne, notatki oraz widoki pochodne (karty pasiek, To-Do, Performance). Hodowla matek, ustawienia i profile publiczne pozostają poza zakresem tej zmiany. Źródło: decyzja użytkownika z review 2026-12-11.
2. **Model jako źródło prawdy:** każda mutacja przechodzi przez wspólną funkcję aktualizacji znormalizowanych wycinków modelu (`apiaries`, `hives`, `uliki`, `notes`, `notesByHive`) i przeliczenia danych pochodnych; widoki nie utrzymują własnych kopii stanu encji.
3. **Propagacja między widokami:** zmiana w karcie szczegółów jest natychmiast odzwierciedlona w liście i pasieczysku, z którego użytkownik przyszedł, bez ponownego wejścia w widok i bez przeładowania strony.
4. **Zakres czasu rzeczywistego:** otwarty widok reaguje na zmiany z Firestore przez `onSnapshot`; widoki nieotwarte korzystają z modelu i przy wejściu uruchamiają właściwy listener. Nie dodajemy globalnych listenerów dla wszystkich danych niezależnie od widoku. Źródło: decyzja użytkownika z review 2026-12-11.
5. **Błąd zapisu:** aktualizacja jest optymistyczna; przy błędzie aplikacja pokazuje komunikat i przywraca ostatni potwierdzony stan encji lub wymusza ponowną synchronizację, tak aby widoki nie pozostały trwale niespójne. Źródło: decyzja użytkownika z review 2026-12-11.
6. **Bez zmian schematu:** zmiana nie dodaje kolekcji, pól Firestore ani reguł bezpieczeństwa; korzysta z istniejących dokumentów i transakcyjnych liczników. Koszt odczytów ma pozostać ograniczony przez współdzielenie i zwalnianie listenerów.
7. **Testy:** wymagane są testy jednostkowe Elm dla logiki propagacji, nawigacji i wycofania błędu oraz testy E2E dla przejść użytkownika bez przeładowania strony; uruchamiane wyłącznie przez `make`.

## Capabilities

### New Capabilities
- `cross-view-data-sync`: spójność danych pasiek między widokami, natychmiastowa propagacja mutacji, reakcja na snapshoty Firestore, wycofanie nieudanych zapisów i pokrycie testami przejść bez odświeżania strony.

### Modified Capabilities
Brak — nowa zdolność dodaje gwarancję przekrojową i nie zmienia wymagań istniejących specyfikacji.

## Impact
- Affected specs: `cross-view-data-sync` (nowa).
- Affected code: `frontend/src/Main.elm` (aktualizacje modelu, nawigacja, przeliczanie widoków pochodnych), `frontend/src/Types/Core.elm` i `frontend/src/Types/Helpers.elm` (wspólne funkcje aktualizacji/przeliczania, jeśli potrzebne), `frontend/src/index.js` (porty zapisów, obsługa błędów, rejestr listenerów i tryb E2E), widoki `ApiaryList.elm`, `PasieczyskoTowarowe.elm`, `HiveDetail.elm`, `Trutowisko.elm`, `UlikDetail.elm`, `Todo.elm`, `Performance.elm` (odczyt bieżącego modelu), testy `frontend/tests/` i `e2e/`.
- Bez zmian: `firestore.rules`, `firestore.indexes.json`, Cloud Functions, schemat dokumentów Firestore, moduły hodowli matek, ustawienia i profile publiczne.
- Wymagane testy: `make elm_test`, `make e2e_test`, `make test_openspec`.
